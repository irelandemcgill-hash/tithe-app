import SwiftUI

// MARK: - Screen 6 — Choose Your Path ("What do you value?", Dev Handoff system)
//
// The method choice — sets selectedMethod and makes all later copy method-aware.
// A SilverCard feed (metallic gradient cards) on the mist canvas; selection
// marks the chosen card in oxblood (the one accent) and does NOT auto-advance.
// Order: Fitness → Future → Philanthropy (locked). Copy: LOCKED v2 doc.
//
// Path labels are DISPLAY-ONLY — persisted TitheMethod rawValues are unchanged;
// stored data and money routing are safe.

struct Screen6_Redirect: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject private var launchConfig = LaunchConfigService.shared

    /// Measured height of the pinned Continue block. The old hardcoded 116pt
    /// clearance didn't scale — at AX5 the grown pill occluded the first path
    /// card (2026-07-08 sweep, F7). Seeded with the shipped value so the first
    /// frame is identical; the measurement replaces it before interaction.
    @State private var pillClearance: CGFloat = 116

    private struct PathCard {
        let method: TitheMethod
        let title: String
        let description: String
    }

    /// The savings path is offered only while the launch flag allows it —
    /// the kill-switch seam. Charity and fitness are never gated.
    private var cards: [PathCard] {
        allCards.filter { $0.method != .future || launchConfig.savingsEnabled }
    }

    private let allCards: [PathCard] = [
        PathCard(
            method: .wellbeing,
            title: "Fitness",
            description: "Your attention protects your health goals. Every distraction becomes a reason to move."
        ),
        PathCard(
            method: .future,
            title: "Future",
            description: "Your attention funds your financial future. Every distraction becomes a deposit."
        ),
        PathCard(
            method: .cause,
            title: "Philanthropy",
            description: "Your attention funds something beyond yourself. Every distraction becomes a contribution."
        ),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    AppText.displayTitle("What do you value?")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Everyone's answer is different. Choose the one that feels like yours.")
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Space.lg)
                .frame(maxWidth: .infinity, alignment: .leading)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Space.lg) {
                        ForEach(cards, id: \.method) { card in
                            SilverCard(
                                name: card.title,
                                subtitle: card.description,
                                isSelected: state.selectedMethod == card.method
                            ) {
                                TitheHaptics.selection()
                                state.selectedMethod = card.method
                            }
                        }
                    }
                    .padding(.top, Space.md)
                    .padding(.bottom, pillClearance) // tracks the pinned pill's real height (F7)
                    .animation(AppMotion.dropdown, value: state.selectedMethod)
                }
            }
            .padding(.horizontal, Space.xl)

            // Pinned Continue over a mist fade for legibility.
            SolidPill(
                title: "Continue",
                isEnabled: state.selectedMethod != nil
            ) {
                state.advance()
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
            .padding(.top, Space.lg)
            .background(
                LinearGradient(colors: [AppColor.mist.opacity(0), AppColor.mist],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            )
            // Feed the block's real height (pill + its paddings) back to the
            // ScrollView clearance above, so growing type can never tuck the
            // last card under the pinned Continue (F7).
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                pillClearance = newHeight
            }
        }
    }
}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}
