import SwiftUI

// MARK: - Screen 5 — Intent ("What are you reclaiming?", Dev Handoff system)
//
// Mist working canvas. Display title + eyebrow, then hairline-separated
// multi-select rows with chip checkboxes (no boxed cards). Selections stored on
// OnboardingState.declaredIntents. Copy: founder-adopted short set (do not
// randomize). Self-chromed (PageHeader).

struct Screen5_Intent: View {
    @EnvironmentObject var state: OnboardingState

    @State private var selected: Set<String> = []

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
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    AppText.displayTitle("What are you reclaiming?")
                        .fixedSize(horizontal: false, vertical: true)
                    AppText.eyebrow("Select all that apply")
                }
                .padding(.top, Space.lg)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(Array(intents.enumerated()), id: \.element) { index, intent in
                            intentRow(intent, showTopHair: index != 0)
                        }
                    }
                }
                .padding(.top, Space.md)

                Spacer(minLength: Space.md)

                SolidPill(
                    title: selected.isEmpty ? "Continue" : "Continue (\(selected.count))",
                    isEnabled: !selected.isEmpty
                ) {
                    state.declaredIntents = Array(selected)
                    state.advance()
                }
                .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
    }

    @ViewBuilder
    private func intentRow(_ intent: String, showTopHair: Bool) -> some View {
        let isSelected = selected.contains(intent)

        Button {
            TitheHaptics.selection()
            if isSelected { selected.remove(intent) } else { selected.insert(intent) }
        } label: {
            VStack(spacing: 0) {
                if showTopHair {
                    Rectangle().fill(AppColor.hair).frame(height: 1)
                }
                HStack(spacing: Space.sm) {
                    Text(intent)
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.ink)
                    Spacer(minLength: Space.sm)
                    checkbox(isSelected)
                }
                .padding(.vertical, 15)
                .frame(minHeight: 44)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .animation(.easeOut(duration: 0.12), value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func checkbox(_ on: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
                .fill(on ? AppColor.ink : Color.clear)
            RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
                .strokeBorder(on ? AppColor.ink : AppColor.ink.opacity(0.40), lineWidth: 1.5)
            if on {
                Image(systemName: "checkmark")
                    .imageScale(.small)
                    .foregroundColor(AppColor.cream)
            }
        }
        .frame(width: 22, height: 22)
    }
}

#Preview {
    Screen5_Intent()
        .environmentObject(OnboardingState())
}
