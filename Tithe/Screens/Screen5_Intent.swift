import SwiftUI

// MARK: - Screen 5 — Intent Declaration ("What are you reclaiming?", suede)
// User names what they are reclaiming. Multi-select suede pills (the design's
// short, centered set — adopted on founder direction R1 2026-06-11: "shorten
// them, more visual interest"; the long-form set retired, CMO may polish).
// Selections stored on OnboardingState.declaredIntents.
// Small brand mark above the headline (founder R1: logo continuity).

struct Screen5_Intent: View {
    @EnvironmentObject var state: OnboardingState

    @State private var selected: Set<String> = []

    // Designer's short set (canvas 03b), founder-adopted. Do not randomize.
    private let intents: [String] = [
        "my mornings",
        "my evenings",
        "deep work",
        "the money that\u{2019}s mine",
        "my body",
        "my sleep",
        "being present",
        "my relationships",
    ]

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedePowder)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 88)

                // Brand mark — continuity from the photo screens (founder R1).
                Image("TitheIcon")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(TitheColors.ink45)
                    .frame(height: 20)
                    .accessibilityHidden(true)
                    .padding(.bottom, 14)

                Text("What are you reclaiming?")
                    .font(TitheTypography.suedeTitle)
                    .tracking(-0.7)
                    .foregroundColor(TitheColors.espressoDeep)

                Text("Select all that apply.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .padding(.top, 9)

                // Intent pills — centered short labels per the design canvas
                // (ReclaimPill: centered Figtree 600 18, check pinned right).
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
            Text(intent)
                .font(Font.custom("Figtree-SemiBold", size: 18, relativeTo: .body))
                .tracking(-0.2)
                .foregroundColor(TitheColors.espressoDeep)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .padding(.horizontal, 40)
                .frame(minHeight: 52)
                .overlay(alignment: .trailing) {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(TitheColors.espressoDeep)
                            .padding(.trailing, 18)
                    }
                }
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
