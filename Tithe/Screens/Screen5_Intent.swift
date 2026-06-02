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
        TitheOnboardingScreen {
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
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

            Spacer().frame(height: 32)

            // Intent pills
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(intents, id: \.self) { intent in
                        TitheSelectionPill(
                            isSelected: selected.contains(intent),
                            action: {
                                if selected.contains(intent) {
                                    selected.remove(intent)
                                } else {
                                    selected.insert(intent)
                                }
                            }
                        ) {
                            Text(intent)
                                .font(TitheTypography.bodySmall)
                        }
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
            .animation(TitheAnimation.default, value: selected.isEmpty)
            .accessibilityHint(selected.isEmpty ? "Select at least one intent first" : "Proceeds to the next step")
        }
    }
}

#Preview {
    Screen5_Intent()
        .environmentObject(OnboardingState())
}
