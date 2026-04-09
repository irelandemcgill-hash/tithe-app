import SwiftUI
import SafariServices
import LinkKit
import FirebaseFirestore
import FirebaseAuth

struct Screen5_MethodSetup: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var bankService: BankConnectionService
    @EnvironmentObject var donationService: DonationService
    @State private var contentVisible = false
    @State private var setupComplete = false
    @State private var selectedAmount: Double = 5.0
    @State private var selectedSteps: Int = 5000
    @State private var selectedCalories: Int = 200
    @State private var selectedCharity: Charity?
    @State private var showBankError = false
    @State private var showDonationBrowser = false
    @State private var showPlaidLink = false
    @State private var isDonating = false
    @State private var showPOAAcknowledgment = false
    @State private var poaAccepted = false

    private let amounts: [Double] = [1, 5, 10]
    private let stepOptions: [Int] = [2000, 5000, 10000]
    private let calorieOptions: [Int] = [100, 200, 500]

    var body: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            if setupComplete {
                completionView
                    .transition(.opacity)
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: 80)
                        setupView
                    }
                }
                .opacity(contentVisible ? 1 : 0)
                .offset(y: contentVisible ? 0 : 20)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                contentVisible = true
            }
        }
        .onChange(of: bankService.linkState) { _, newState in
            handleBankStateChange(newState)
        }
        .onChange(of: donationService.donationState) { _, newState in
            handleDonationStateChange(newState)
        }
        .sheet(isPresented: $showDonationBrowser) {
            if let charity = selectedCharity {
                SafariView(url: donationService.donateURL(charity: charity, amount: selectedAmount))
                    .ignoresSafeArea()
            }
        }
        .sheet(isPresented: $showPOAAcknowledgment) {
            poaAcknowledgmentSheet
        }
        .fullScreenCover(isPresented: $showPlaidLink) {
            if let token = bankService.currentLinkToken {
                PlaidLinkView(
                    linkToken: token,
                    onSuccess: { publicToken, institution, accountName, mask, accountType in
                        showPlaidLink = false
                        bankService.handleSuccess(
                            publicToken: publicToken,
                            institutionName: institution,
                            accountName: accountName,
                            accountMask: mask,
                            accountType: accountType
                        )
                    },
                    onExit: {
                        showPlaidLink = false
                        bankService.handleExit()
                    }
                )
                .ignoresSafeArea()
            }
        }
    }

    // MARK: - Bank State Handler

    private func handleBankStateChange(_ newState: PlaidLinkState) {
        switch newState {
        case .ready:
            // Link token received — present Plaid Link UI
            if bankService.mode == .live {
                showPlaidLink = true
            }
        case .success(let account):
            state.titheAmount = selectedAmount
            state.linkedAccount = account
            showBankError = false
            withAnimation(.easeInOut(duration: 0.5)) {
                setupComplete = true
            }
        case .error(let error):
            if error != .userExited {
                showBankError = true
            }
        case .idle, .loading:
            break
        }
    }

    private func handleDonationStateChange(_ newState: DonationState) {
        switch newState {
        case .completed(let result):
            isDonating = false
            showDonationBrowser = false
            state.titheAmount = result.amount
            state.selectedCharity = selectedCharity
            withAnimation(.easeInOut(duration: 0.5)) {
                setupComplete = true
            }
        case .donating:
            isDonating = true
        case .failed:
            isDonating = false
            showDonationBrowser = false
        case .idle:
            isDonating = false
        }
    }

    // MARK: - Setup View

    @ViewBuilder
    private var setupView: some View {
        VStack(spacing: 0) {
            // Method icon and title
            VStack(spacing: 16) {
                Image(systemName: state.selectedMethod?.iconName ?? "questionmark")
                    .font(.system(size: 36))
                    .foregroundColor(.titheChartreuse)

                Text(state.selectedMethod?.rawValue ?? "")
                    .font(TitheFont.serif(28))
                    .foregroundColor(.titheCream)
            }

            Spacer()
                .frame(height: 40)

            // Method-specific content
            switch state.selectedMethod {
            case .future:
                futureSetup
            case .cause:
                causeSetup
            case .wellbeing:
                wellbeingSetup
            case .none:
                EmptyView()
            }

            Spacer()
                .frame(height: 40)

            // Skip option
            Button(action: { state.advance() }) {
                Text("Skip for now")
                    .font(TitheFont.light(14))
                    .foregroundColor(.titheCreamMuted)
                    .underline()
            }
            .padding(.bottom, 60)
        }
    }

    // MARK: - Completion View

    @ViewBuilder
    private var completionView: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(.titheChartreuse)

                Text("Your tithe is set.")
                    .font(TitheFont.serif(28))
                    .foregroundColor(.titheCream)

                Text(benchmarkSummary)
                    .font(TitheFont.light(15))
                    .foregroundColor(.titheCreamMuted)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            TitheContinueButton(title: "Continue") {
                state.advance()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }

    private var benchmarkSummary: String {
        switch state.selectedMethod {
        case .future:
            if let account = bankService.linkedAccount {
                return "\(account.displayName)\n$\(Int(selectedAmount)) per slip"
            }
            return "$\(Int(selectedAmount)) per slip"
        case .cause:
            if let charity = selectedCharity {
                return "$\(Int(selectedAmount)) to \(charity.name)"
            }
            return "$\(Int(selectedAmount)) per slip"
        case .wellbeing:
            return "\(selectedSteps.formatted()) steps or \(selectedCalories) cal to unlock"
        case .none:
            return ""
        }
    }

    // MARK: - Future (Savings) Setup

    private var isConnecting: Bool {
        if case .loading = bankService.linkState { return true }
        return false
    }

    @ViewBuilder
    private var futureSetup: some View {
        VStack(spacing: 28) {
            Text("When you break focus, a deposit\ngoes straight to your savings.")
                .font(TitheFont.light(16))
                .foregroundColor(.titheCream.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            BenchmarkSection(title: "Your benchmark") {
                HStack(spacing: 12) {
                    ForEach(amounts, id: \.self) { amount in
                        AmountPill(
                            amount: amount,
                            isSelected: selectedAmount == amount
                        ) {
                            selectedAmount = amount
                        }
                    }
                }
            }

            // Connect Your Bank button — shows POA acknowledgment before starting Plaid Link
            Button(action: {
                showBankError = false
                showPOAAcknowledgment = true
            }) {
                HStack(spacing: 10) {
                    if isConnecting {
                        ProgressView()
                            .tint(.titheGreen)
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "building.columns")
                            .font(.system(size: 16))
                    }
                    Text(isConnecting ? "Connecting..." : "Connect Your Bank")
                        .font(TitheFont.medium(16))
                }
                .foregroundColor(.titheGreen)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.titheCream)
                .opacity(isConnecting ? 0.7 : 1.0)
            }
            .disabled(isConnecting)
            .padding(.horizontal, 32)

            // Error message (inline, brand-appropriate)
            if showBankError, case .error(let error) = bankService.linkState {
                VStack(spacing: 12) {
                    if let message = error.errorDescription {
                        Text(message)
                            .font(TitheFont.light(14))
                            .foregroundColor(.titheCream.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    if error.recoverySuggestion != nil {
                        Button(action: {
                            showBankError = false
                            bankService.reset()
                        }) {
                            Text("Try Again")
                                .font(TitheFont.medium(14))
                                .foregroundColor(.titheChartreuse)
                                .underline()
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
                .padding(.horizontal, 32)
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - POA Acknowledgment Sheet

    @ViewBuilder
    private var poaAcknowledgmentSheet: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 48)

                VStack(spacing: 24) {
                    Text("Authorization")
                        .font(TitheFont.serif(24))
                        .foregroundColor(.titheCream)

                    VStack(spacing: 12) {
                        Text("I authorize Tithe to transfer up to $\(Int(selectedAmount)) per session from my linked account to my savings.")
                            .font(TitheFont.light(16))
                            .foregroundColor(.titheCream)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)

                        Text("This authorization covers all future focus session consequences. You can revoke it by unlinking your account.")
                            .font(TitheFont.light(13))
                            .foregroundColor(.titheCreamMuted)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                    }
                    .padding(.horizontal, 32)
                }

                Spacer()

                VStack(spacing: 16) {
                    // Accept button
                    Button(action: {
                        showPOAAcknowledgment = false
                        poaAccepted = true
                        storePOAAuthorization(amount: selectedAmount)
                        Task {
                            await bankService.fetchLinkToken()
                        }
                    }) {
                        Text("Accept")
                            .font(TitheFont.medium(16))
                            .foregroundColor(.titheGreen)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.titheChartreuse)
                    }
                    .padding(.horizontal, 32)

                    // Cancel link
                    Button(action: {
                        showPOAAcknowledgment = false
                    }) {
                        Text("Cancel")
                            .font(TitheFont.light(14))
                            .foregroundColor(.titheCreamMuted)
                            .underline()
                    }
                }
                .padding(.bottom, 60)
            }
        }
    }

    private func storePOAAuthorization(amount: Double) {
        let authText = "I authorize Tithe to transfer up to $\(Int(amount)) per session from my linked account to my savings."

        // Store locally for use during transfer calls
        UserDefaults.standard.set(authText, forKey: "tithe.poa.authorizationText")

        // Store to Firestore for audit trail
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        db.collection("users").document(uid).collection("poaAuthorization").document("current").setData([
            "authorizedAt": FieldValue.serverTimestamp(),
            "authorizationText": authText,
            "userId": uid,
            "maxAmount": amount
        ]) { error in
            if let error = error {
                print("[Tithe] POA Firestore write failed: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Cause (Charity) Setup

    @ViewBuilder
    private var causeSetup: some View {
        VStack(spacing: 28) {
            Text("When you break focus, a donation\ngoes to a cause you believe in.")
                .font(TitheFont.light(16))
                .foregroundColor(.titheCream.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            VStack(spacing: 0) {
                ForEach(Charity.curated) { charity in
                    CharityRow(
                        name: charity.name,
                        category: charity.category,
                        isSelected: selectedCharity?.id == charity.id
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedCharity = charity
                        }
                    }
                    if charity.id != Charity.curated.last?.id {
                        Divider().background(Color.titheCream.opacity(0.1))
                    }
                }
            }
            .padding(.horizontal, 32)

            BenchmarkSection(title: "Your benchmark") {
                HStack(spacing: 12) {
                    ForEach(amounts, id: \.self) { amount in
                        AmountPill(
                            amount: amount,
                            isSelected: selectedAmount == amount
                        ) {
                            selectedAmount = amount
                        }
                    }
                }
            }

            if let charity = selectedCharity {
                Button(action: {
                    Task {
                        await donationService.startDonation(charity: charity, amount: selectedAmount)
                        // In live mode, open the browser after state is set to .donating
                        if donationService.mode == .live {
                            showDonationBrowser = true
                        }
                    }
                }) {
                    HStack(spacing: 10) {
                        if isDonating {
                            ProgressView()
                                .tint(.titheGreen)
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 16))
                        }
                        Text(isDonating ? "Processing..." : "Confirm")
                            .font(TitheFont.medium(16))
                    }
                    .foregroundColor(.titheGreen)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.titheCream)
                    .opacity(isDonating ? 0.7 : 1.0)
                }
                .disabled(isDonating)
                .padding(.horizontal, 32)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }

    // MARK: - Wellbeing (Activity) Setup

    @ViewBuilder
    private var wellbeingSetup: some View {
        VStack(spacing: 28) {
            Text("When you break focus, earn your\nunlock through movement.")
                .font(TitheFont.light(16))
                .foregroundColor(.titheCream.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            VStack(spacing: 8) {
                Image(systemName: "heart.text.square")
                    .font(.system(size: 32))
                    .foregroundColor(.titheChartreuse)

                Text("Tithe uses Apple Health to\nverify your activity.")
                    .font(TitheFont.light(15))
                    .foregroundColor(.titheCream.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            BenchmarkSection(title: "Steps to unlock") {
                HStack(spacing: 12) {
                    ForEach(stepOptions, id: \.self) { steps in
                        BenchmarkPill(
                            label: steps.formatted(),
                            isSelected: selectedSteps == steps
                        ) {
                            selectedSteps = steps
                        }
                    }
                }
            }

            BenchmarkSection(title: "Or calories burned") {
                HStack(spacing: 12) {
                    ForEach(calorieOptions, id: \.self) { cal in
                        BenchmarkPill(
                            label: "\(cal) cal",
                            isSelected: selectedCalories == cal
                        ) {
                            selectedCalories = cal
                        }
                    }
                }
            }

            Button(action: {
                state.stepsBenchmark = selectedSteps
                state.caloriesBenchmark = selectedCalories
                withAnimation(.easeInOut(duration: 0.5)) {
                    setupComplete = true
                }
            }) {
                HStack(spacing: 10) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16))
                    Text("Connect Apple Health")
                        .font(TitheFont.medium(16))
                }
                .foregroundColor(.titheGreen)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.titheCream)
            }
            .padding(.horizontal, 32)
        }
    }
}

// MARK: - Supporting Views

struct BenchmarkSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 14) {
            Text(title)
                .font(TitheFont.medium(13))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundColor(.titheCreamMuted)

            content
        }
    }
}

struct BenchmarkPill: View {
    let label: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(TitheFont.medium(15))
                .foregroundColor(isSelected ? .titheGreen : .titheCream)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isSelected ? Color.titheCream : Color.clear)
                .overlay(
                    Rectangle()
                        .strokeBorder(
                            isSelected ? Color.clear : Color.titheCream.opacity(0.3),
                            lineWidth: 1
                        )
                )
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

struct AmountPill: View {
    let amount: Double
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text("$\(Int(amount))")
                .font(TitheFont.medium(17))
                .foregroundColor(isSelected ? .titheGreen : .titheCream)
                .frame(width: 72, height: 44)
                .background(isSelected ? Color.titheCream : Color.clear)
                .overlay(
                    Rectangle()
                        .strokeBorder(
                            isSelected ? Color.clear : Color.titheCream.opacity(0.3),
                            lineWidth: 1
                        )
                )
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

struct CharityRow: View {
    let name: String
    let category: String
    var isSelected: Bool = false
    var onTap: (() -> Void)?

    var body: some View {
        Button(action: { onTap?() }) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(TitheFont.medium(15))
                        .foregroundColor(.titheCream)
                    Text(category)
                        .font(TitheFont.light(13))
                        .foregroundColor(.titheCreamMuted)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.titheChartreuse)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .light))
                        .foregroundColor(.titheCreamMuted)
                }
            }
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    let state = OnboardingState()
    state.selectedMethod = .cause
    return Screen5_MethodSetup()
        .environmentObject(state)
        .environmentObject(BankConnectionService())
        .environmentObject(DonationService())
}
