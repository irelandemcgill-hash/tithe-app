import SwiftUI

// MARK: - Screen 9B — Link Accounts
// Conditional: shown only when selectedMethod == .future (savings/investments path).
// Three-part screen:
//   1. Destination type choice (Savings vs Investments) — cosmetic, drives copy throughout app
//   2. Link checking account (source) — Plaid Link
//   3. Link destination account (savings/investment) — Plaid Link
// "Skip for now" allowed — consequences recorded as .owed until accounts linked.

struct Screen9B_LinkAccounts: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var bankService: BankConnectionService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentVisible = false

    /// Tracks which linking step we're on within this screen.
    enum LinkStep {
        case chooseDestination // Step 1: pick Savings vs Investments
        case linkChecking     // Step 2: Plaid Link for checking
        case linkDestination  // Step 3: Plaid Link for savings/investment
        case complete         // Both linked — ready to advance
    }

    @State private var linkStep: LinkStep = .chooseDestination

    /// Whether a Plaid Link sheet is actively presented.
    @State private var showingPlaidLink = false

    /// Nacha/Dwolla require the user to authorize debits of their account. Captured
    /// on the complete step, where the source/destination accounts and amount are known.
    @State private var hasAuthorizedDebit = false

    /// Set when the destination funding source could not be created (most often a
    /// non-ACH-routable brokerage/investment account). Surfaced on the destination
    /// step so the user can pick an ACH-capable account instead of silently
    /// advancing into a broken setup.
    @State private var destinationLinkError: String?
    @State private var isVerifyingDestination = false
    @State private var sourceLinkError: String?
    @State private var isVerifyingSource = false

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 100)

                // Dynamic content based on step
                switch linkStep {
                case .chooseDestination:
                    destinationChoiceContent
                case .linkChecking:
                    linkCheckingContent
                case .linkDestination:
                    linkDestinationContent
                case .complete:
                    completeContent
                }

                Spacer()

                // Bottom actions
                bottomActions

                Spacer().frame(height: 60)
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .onAppear {
            // If user already chose and linked accounts (came back from later screen), restore state
            if state.linkedAccount != nil && state.linkedDestinationAccount != nil {
                linkStep = .complete
            } else if state.linkedAccount != nil {
                linkStep = .linkDestination
            }

            withAnimation(TitheAnimation.motion(TitheAnimation.entrance.delay(0.2), reduceMotion: reduceMotion)) {
                contentVisible = true
            }
        }
        .sheet(isPresented: $showingPlaidLink) {
            if let token = bankService.currentLinkToken {
                PlaidLinkView(
                    linkToken: token,
                    bankService: bankService,
                    onSuccess: { publicToken, institution, accountName, mask, type, accountId in
                        handleLinkSuccess(
                            publicToken: publicToken,
                            institutionName: institution,
                            accountName: accountName,
                            accountMask: mask,
                            accountType: type,
                            accountId: accountId
                        )
                        showingPlaidLink = false
                    },
                    onExit: {
                        bankService.handleExit()
                        showingPlaidLink = false
                    }
                )
            }
        }
    }

    // MARK: - Step 1: Destination Choice

    private var destinationChoiceContent: some View {
        VStack(spacing: 0) {
            Text("Where does your\ntithe go?")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 12)

            Text("Choose where your money redirects\nwhen focus breaks.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer().frame(height: 32)

            VStack(spacing: 16) {
                destinationCard(.savings)
                destinationCard(.investments)
            }
            .padding(.horizontal, 32)
        }
    }

    private func destinationCard(_ type: DestinationType) -> some View {
        let isSelected = state.destinationType == type

        return Button {
            TitheHaptics.tap()
            state.destinationType = type
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(type == .savings ? "Savings" : "Investments")
                    .font(TitheTypography.ctaMedium)
                    .foregroundColor(TitheColors.cream)

                Text(type.subtitle)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                    .lineSpacing(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(TitheColors.espressoDeep)
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.none)
                    .strokeBorder(
                        isSelected ? TitheColors.interactive : TitheColors.cream.opacity(TitheOpacity.light),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Circle()
                        .fill(TitheColors.interactive)
                        .frame(width: 8, height: 8)
                        .padding(12)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to select")
        .animation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion), value: isSelected)
    }

    // MARK: - Step 2: Link Checking

    private var linkCheckingContent: some View {
        VStack(spacing: 0) {
            Text("Link your\nchecking account.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 12)

            Text("This is where your tithe is drawn from\nwhen you break focus early.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer().frame(height: 40)

            if let account = state.linkedAccount {
                // Already linked — show confirmation
                linkedAccountBadge(account)
            } else if isVerifyingSource {
                // Holds here until the Dwolla source funding source is confirmed.
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(TitheColors.cream)
                    Text("Setting up transfers…")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                }
                .frame(maxWidth: .infinity, minHeight: 44)
            } else {
                linkAccountButton(label: "Connect Checking") {
                    sourceLinkError = nil
                    bankService.linkingPurpose = .source
                    Task { await bankService.fetchLinkToken() }
                }
                .onChange(of: bankService.linkState) { _, newState in
                    if case .ready = newState {
                        if bankService.mode == .mock {
                            mockLinkSuccess()
                        } else {
                            showingPlaidLink = true
                        }
                    }
                }
            }

            if let sourceLinkError {
                Spacer().frame(height: 16)
                Text(sourceLinkError)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.destructive)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }
        }
    }

    // MARK: - Step 3: Link Destination

    private var linkDestinationContent: some View {
        VStack(spacing: 0) {
            let label = state.destinationType.label
            Text("Link your\n\(label) account.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 12)

            Text("This is where your tithe lands\nwhen you break focus early.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer().frame(height: 40)

            if let account = state.linkedDestinationAccount {
                linkedAccountBadge(account)
            } else if isVerifyingDestination {
                // Live destination linking holds here until the Dwolla funding
                // source is confirmed — the account isn't "linked" until then.
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(TitheColors.cream)
                    Text("Setting up transfers…")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                }
                .frame(maxWidth: .infinity, minHeight: 44)
            } else {
                linkAccountButton(label: "Connect \(state.destinationType == .savings ? "Savings" : "Investment") Account") {
                    destinationLinkError = nil
                    bankService.linkingPurpose = .destination
                    Task { await bankService.fetchLinkToken() }
                }
                .onChange(of: bankService.linkState) { _, newState in
                    if case .ready = newState {
                        if bankService.mode == .mock {
                            mockLinkSuccess()
                        } else {
                            showingPlaidLink = true
                        }
                    }
                }
            }

            if let destinationLinkError {
                Spacer().frame(height: 16)
                Text(destinationLinkError)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.destructive)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }

            // Show checking confirmation above
            if let source = state.linkedAccount {
                Spacer().frame(height: 24)
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(TitheColors.interactive)
                    Text(source.displayName)
                        .font(TitheTypography.labelSmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))
                }
            }
        }
    }

    // MARK: - Complete

    /// The exact ACH debit authorization shown to and accepted by the user. Written
    /// verbatim to `tithe.poa.authorizationText` — the key SettlementService and
    /// ConsequenceService already send to Dwolla on every transfer.
    private var achAuthorizationText: String {
        let amount = Int(state.titheAmount)
        let source = state.linkedAccount?.displayName ?? "my linked checking account"
        let destination = state.linkedDestinationAccount?.displayName ?? "my linked \(state.destinationType.label) account"
        return "I authorize Tithe to debit \(source) $\(amount) each time I end a focus session early, and to transfer that amount to \(destination). This authorization stays in effect until I revoke it by removing my linked account in Settings or emailing support@takeyourtithe.com."
    }

    private var completeContent: some View {
        VStack(spacing: 0) {
            Text("Linked.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 20)

            if let source = state.linkedAccount {
                accountRow(label: "From", account: source)
            }

            Spacer().frame(height: 12)

            Image(systemName: "arrow.down")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(TitheColors.interactive)
                .accessibilityHidden(true)

            Spacer().frame(height: 12)

            if let dest = state.linkedDestinationAccount {
                accountRow(label: "To", account: dest)
            }

            Spacer().frame(height: 24)

            Text("When focus breaks, $\(Int(state.titheAmount)) moves\nfrom checking to \(state.destinationType.label).")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer().frame(height: 28)

            TitheConsentRow(
                isOn: $hasAuthorizedDebit,
                accessibilityLabel: achAuthorizationText,
                onDark: true
            ) {
                Text(achAuthorizationText)
                    .font(TitheTypography.captionSmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 32)
        }
    }

    private func accountRow(label: String, account: LinkedAccount) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))
                .frame(width: 36, alignment: .trailing)

            Text(account.displayName)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream)
        }
    }

    // MARK: - Reusable Components

    private func linkedAccountBadge(_ account: LinkedAccount) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(TitheColors.interactive)

            VStack(alignment: .leading, spacing: 2) {
                Text(account.displayName)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream)
                Text("Connected")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))
            }

            Spacer()
        }
        .padding(20)
        .background(TitheColors.cream.opacity(TitheOpacity.subtle))
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.none)
                .strokeBorder(TitheColors.interactive.opacity(TitheOpacity.medium), lineWidth: 1)
        )
        .padding(.horizontal, 32)
    }

    private func linkAccountButton(label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if case .loading = bankService.linkState {
                    ProgressView()
                        .tint(TitheColors.espressoDeep)
                } else {
                    Image(systemName: "link")
                        .font(.system(size: 14, weight: .medium))
                }
                Text(label)
                    .font(TitheTypography.labelMedium)
            }
            .foregroundColor(TitheColors.espressoDeep)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(TitheColors.interactive)
        }
        .padding(.horizontal, 32)
        .disabled(bankService.linkState == .loading)
    }

    // MARK: - Bottom Actions

    private var bottomActions: some View {
        VStack(spacing: 16) {
            switch linkStep {
            case .chooseDestination:
                TitheContinueButton(title: "Continue") {
                    withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                        linkStep = .linkChecking
                    }
                }
                .padding(.horizontal, 32)

            case .linkChecking:
                if state.linkedAccount != nil {
                    TitheContinueButton(title: "Continue") {
                        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                            linkStep = .linkDestination
                        }
                        bankService.reset()
                    }
                    .padding(.horizontal, 32)
                }

                if !isVerifyingSource {
                    skipButton
                }

            case .linkDestination:
                if state.linkedDestinationAccount != nil {
                    TitheContinueButton(title: "Continue") {
                        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                            linkStep = .complete
                        }
                    }
                    .padding(.horizontal, 32)
                }

                // Hide skip while a destination link is verifying — otherwise the
                // in-flight Task could set linkedDestinationAccount after the user
                // has already advanced past this screen.
                if !isVerifyingDestination {
                    skipButton
                }

            case .complete:
                TitheContinueButton(title: "Continue") {
                    let authText = achAuthorizationText
                    // Persist the exact authorization shown — consumed by SettlementService
                    // and ConsequenceService on every transfer — plus an auditable
                    // server-side consent record (IP + timestamp).
                    UserDefaults.standard.set(authText, forKey: "tithe.poa.authorizationText")
                    UserDefaults.standard.set(Date(), forKey: "tithe.poa.authorizationAcceptedAt")
                    Task { await bankService.recordConsent(type: "ach_authorization", text: authText) }
                    state.advance()
                }
                .padding(.horizontal, 32)
                .opacity(hasAuthorizedDebit ? 1 : TitheOpacity.disabled)
                .disabled(!hasAuthorizedDebit)
                .animation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion), value: hasAuthorizedDebit)
            }
        }
    }

    private var skipButton: some View {
        Button {
            state.advance()
        } label: {
            Text("I'll do this later")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.disabled))
        }
    }

    // MARK: - Mock Link (DEBUG)

    /// Simulates a successful Plaid Link in mock mode without presenting the SDK.
    private func mockLinkSuccess() {
        let mock = bankService.mockLinkedAccount
        handleLinkSuccess(
            publicToken: mock.publicToken,
            institutionName: mock.institutionName,
            accountName: mock.accountName,
            accountMask: mock.accountMask,
            accountType: mock.accountType
        )
    }

    // MARK: - Plaid Link Handling

    private func handleLinkSuccess(publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String, accountId: String = "") {
        let account = LinkedAccount(
            institutionName: institutionName,
            accountName: accountName,
            accountMask: accountMask,
            accountType: accountType
        )

        switch bankService.linkingPurpose {
        case .source:
            // Use existing BankConnectionService flow — saves account, exchanges token.
            sourceLinkError = nil
            bankService.handleSuccess(
                publicToken: publicToken,
                institutionName: institutionName,
                accountName: accountName,
                accountMask: accountMask,
                accountType: accountType,
                accountId: accountId
            )
            if bankService.mode == .live {
                // Live: commit the linked-account state + advance ONLY once the Dwolla
                // SOURCE funding source actually exists. If it can't be created, the
                // rail has no account to debit, so surface an error and let the user
                // retry rather than advancing into a silently broken setup. Identity-
                // match verification stays non-blocking — it's a fraud signal, not a gate.
                isVerifyingSource = true
                Task {
                    let ok = await bankService.createDwollaFundingSource(
                        purpose: .source,
                        accountName: "\(institutionName) \(accountName)"
                    )
                    let _ = await bankService.verifyAccountOwnership(purpose: .source)
                    await MainActor.run {
                        isVerifyingSource = false
                        if ok {
                            state.linkedAccount = account
                            withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                                linkStep = .linkDestination
                            }
                        } else {
                            sourceLinkError = "We couldn't set up transfers from that account. Make sure it's a checking account that supports transfers, then try again."
                        }
                        bankService.reset()
                    }
                }
            } else {
                // Mock mode: no backend wiring — link + advance after a brief beat.
                state.linkedAccount = account
                Task {
                    try? await Task.sleep(for: .seconds(0.8))
                    withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                        linkStep = .linkDestination
                    }
                    bankService.reset()
                }
            }

        case .destination:
            bankService.activeHandler = nil
            destinationLinkError = nil
            if bankService.mode == .live {
                // Live: do NOT link optimistically. A non-ACH-routable account
                // (common for pure investment/brokerage holding accounts) fails
                // funding-source creation; commit the link + advance ONLY once the
                // Dwolla destination funding source actually exists. Holding the
                // link until success keeps the Continue button from appearing mid-
                // verification (it gates on linkedDestinationAccount != nil).
                isVerifyingDestination = true
                Task {
                    await bankService.exchangePublicToken(publicToken, accountId: accountId)
                    let ok = await bankService.createDwollaFundingSource(
                        purpose: .destination,
                        accountName: "\(institutionName) \(accountName)"
                    )
                    await MainActor.run {
                        isVerifyingDestination = false
                        if ok {
                            state.linkedDestinationAccount = account
                            withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                                linkStep = .complete
                            }
                        } else {
                            destinationLinkError = "We couldn't set up transfers to that account. For investments, connect your brokerage's cash or spending account (the one with a routing and account number), or choose savings instead."
                        }
                    }
                }
            } else {
                // Mock mode: no backend wiring — link + advance after a brief beat.
                state.linkedDestinationAccount = account
                Task {
                    try? await Task.sleep(for: .seconds(0.8))
                    withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                        linkStep = .complete
                    }
                }
            }
        }
    }
}

#Preview {
    Screen9B_LinkAccounts()
        .environmentObject(OnboardingState())
        .environmentObject(BankConnectionService())
}
