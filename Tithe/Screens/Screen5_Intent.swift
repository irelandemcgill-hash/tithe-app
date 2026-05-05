import SwiftUI

// MARK: - Screen 5 — Intent Declaration
// User names what they are reclaiming. Multi-select pills, ascending-stakes order.
// Selections stored on OnboardingState.declaredIntents (persisted to UserProfile).
// Progress bar begins on this screen. CTA disabled until at least one selection.
// Order is intentional — ascending from time through cognitive through material/physical
// through relational to identity. Do not randomize.

struct Screen5_Intent: View {
    @EnvironmentObject var state: OnboardingState

    @State private var selected: Set<String> = []
    @State private var contentVisible = false

    private let intents: [String] = [
        "My mornings.",
        "The hours I lose to apps I don\u{2019}t respect.",
        "Room to think clearly.",
        "My capacity for deep work.",
        "The money that\u{2019}s mine when my attention is.",
        "My body, and what I can do with it.",
        "The time I owe to the people in my life.",
        "The version of me that is fully present.",
    ]

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 100)

                // Headline
                Text("What are you reclaiming?")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Spacer().frame(height: 8)

                // Instruction
                Text("Select all that apply.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(0.5))

                Spacer().frame(height: 32)

                // Intent pills
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(intents, id: \.self) { intent in
                            intentPill(intent)
                        }
                    }
                    .padding(.horizontal, 32)
                }

                Spacer()

                // CTA — disabled until at least one selection
                TitheContinueButton(title: "Continue") {
                    state.declaredIntents = Array(selected)
                    state.advance()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(selected.isEmpty ? 0.3 : 1.0)
                .disabled(selected.isEmpty)
                .animation(.easeInOut(duration: 0.2), value: selected.isEmpty)
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
    }

    // MARK: - Intent Pill

    private func intentPill(_ intent: String) -> some View {
        let isSelected = selected.contains(intent)

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if isSelected {
                selected.remove(intent)
            } else {
                selected.insert(intent)
            }
        } label: {
            Text(intent)
                .font(TitheTypography.bodySmall)
                .foregroundColor(isSelected ? TitheColors.onboardingDark : TitheColors.cream.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(isSelected ? TitheColors.chartreuse : .clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 0)
                        .strokeBorder(
                            isSelected ? TitheColors.chartreuse : TitheColors.cream.opacity(0.25),
                            lineWidth: 1
                        )
                )
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

#Preview {
    Screen5_Intent()
        .environmentObject(OnboardingState())
}
