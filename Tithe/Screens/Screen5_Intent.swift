import SwiftUI

// MARK: - Screen 5 — Intent Declaration ("What are you reclaiming?", suede)
// User names what they are reclaiming. Multi-select suede pills, ascending-
// stakes order. Selections stored on OnboardingState.declaredIntents.
// Ground: suede powder (design 03b layout; this screen's copy is the app's
// existing CMO-approved set — the v2 copy doc omits this screen, and the
// design's short alternates are routed to CMO as options).
// Order is intentional — do not randomize.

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
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedePowder)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 96)

                Text("What are you reclaiming?")
                    .font(TitheTypography.suedeTitle)
                    .tracking(-0.7)
                    .foregroundColor(TitheColors.espressoDeep)

                Text("Select all that apply.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .padding(.top, 9)

                // Intent pills — leading-aligned (the app's long-form intents
                // need the room; the design's centered pills assume short labels).
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 8) {
                        ForEach(intents, id: \.self) { intent in
                            intentPill(intent)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .padding(.top, 18)

                Spacer(minLength: 12)

                TitheSuedeCTA(
                    title: selected.isEmpty ? "Continue" : "Continue (\(selected.count))",
                    kind: .denim,
                    isEnabled: !selected.isEmpty
                ) {
                    state.declaredIntents = Array(selected)
                    state.advance()
                }
                .animation(TitheAnimation.default, value: selected.isEmpty)
                .accessibilityHint(selected.isEmpty ? "Select at least one intent first" : "Proceeds to the next step")
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
    }

    @ViewBuilder
    private func intentPill(_ intent: String) -> some View {
        let isSelected = selected.contains(intent)

        Button {
            TitheHaptics.selection()
            if isSelected {
                selected.remove(intent)
            } else {
                selected.insert(intent)
            }
        } label: {
            HStack(spacing: 10) {
                Text(intent)
                    .font(Font.custom("Figtree-SemiBold", size: 16, relativeTo: .body))
                    .foregroundColor(TitheColors.espressoDeep)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(TitheColors.espressoDeep)
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .frame(minHeight: 52)
            .background(isSelected ? TitheColors.skye : TitheColors.suedeFace.opacity(0.66))
            .overlay(
                RoundedRectangle(cornerRadius: 26)
                    .strokeBorder(
                        isSelected ? TitheColors.ink28 : TitheColors.inkLine,
                        lineWidth: 1
                    )
            )
            .cornerRadius(26)
            .shadow(
                color: isSelected ? TitheColors.espressoDeep.opacity(0.12) : .clear,
                radius: 3, x: 0, y: 1
            )
        }
        .buttonStyle(.plain)
        .animation(TitheAnimation.default, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    Screen5_Intent()
        .environmentObject(OnboardingState())
}
