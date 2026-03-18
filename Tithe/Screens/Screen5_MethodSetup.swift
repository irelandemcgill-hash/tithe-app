import SwiftUI

struct Screen5_MethodSetup: View {
    @EnvironmentObject var state: OnboardingState
    @State private var contentVisible = false
    @State private var setupComplete = false
    @State private var selectedAmount: Double = 5.0
    @State private var selectedSteps: Int = 5000
    @State private var selectedCalories: Int = 200
    @State private var selectedCharity: String?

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
    }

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
            return "$\(Int(selectedAmount)) per slip"
        case .cause:
            if let charity = selectedCharity {
                return "$\(Int(selectedAmount)) to \(charity)"
            }
            return "$\(Int(selectedAmount)) per slip"
        case .wellbeing:
            return "\(selectedSteps.formatted()) steps or \(selectedCalories) cal to unlock"
        case .none:
            return ""
        }
    }

    // MARK: - Future (Savings) Setup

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

            Button(action: {
                state.titheAmount = selectedAmount
                withAnimation(.easeInOut(duration: 0.5)) {
                    setupComplete = true
                }
            }) {
                HStack(spacing: 10) {
                    Image(systemName: "building.columns")
                        .font(.system(size: 16))
                    Text("Connect Your Bank")
                        .font(TitheFont.medium(16))
                }
                .foregroundColor(.titheGreen)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.titheCream)
            }
            .padding(.horizontal, 32)
        }
        .padding(.horizontal, 24)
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
                ForEach(charities, id: \.name) { charity in
                    CharityRow(
                        name: charity.name,
                        category: charity.category,
                        isSelected: selectedCharity == charity.name
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedCharity = charity.name
                        }
                    }
                    if charity.name != charities.last?.name {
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

            if selectedCharity != nil {
                Button(action: {
                    state.titheAmount = selectedAmount
                    withAnimation(.easeInOut(duration: 0.5)) {
                        setupComplete = true
                    }
                }) {
                    Text("Confirm")
                        .font(TitheFont.medium(16))
                        .foregroundColor(.titheGreen)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.titheCream)
                }
                .padding(.horizontal, 32)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }

    private var charities: [(name: String, category: String)] {
        [
            ("Doctors Without Borders", "Healthcare"),
            ("Khan Academy", "Education"),
            ("The Nature Conservancy", "Environment"),
            ("Feeding America", "Hunger Relief"),
            ("St. Jude Children's", "Medical Research"),
        ]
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
    state.selectedMethod = .wellbeing
    return Screen5_MethodSetup()
        .environmentObject(state)
}
