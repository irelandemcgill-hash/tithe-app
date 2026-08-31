import SwiftUI

// MARK: - Screen 6B — Path, Made Concrete (Onboarding Redesign Task 5, spec §3/§4)
//
// Rebuilt on the shared `StatementScreen` scaffold: the full-bleed
// `pathConcreteBackdrop` photo ground, replacing the shipped dusk-espresso
// `CommitmentCover` + hand-rolled blue-headline/cream-body layout. The node
// (`Tithe Prototype.dc.html`, case 'pathConcrete') is a `statement: true`
// node like problem/tagline: ONE fixed headline, "Nothing is lost.", plus a
// single method-aware sub line — not the shipped four-line body-copy list.
//
// Method-aware sub: `CopyBank.PathConcrete.sub(for:)` — a pure function
// (same posture as `CopyBank.CommitReview.setValueMoney(amount:)`), so all
// three paths are unit-testable without a render pass. Verbatim per node:
//   future    "Twenty-five dollars leaves the feed and lands in your savings."
//   wellbeing "Step away early and the time is repaid in movement."
//   cause     "Twenty-five dollars goes to the cause you name."
// `.none` is defensive only — `state.selectedMethod` is set on `.redirect`
// (the fork, immediately before this screen in the sequence table,
// `OnboardingState.swift`), whose own Continue CTA is disabled until a
// method is chosen (`Screen6_Redirect.swift`: `isEnabled: state.
// selectedMethod != nil`) — this screen never actually renders the nil
// branch in the shipped flow.
//
// `CommitmentCover`/`GhostPill` usage removed here — both components stay
// (grepped: `CommitmentCover` is still live on `Screen13_Paywall.swift`,
// `GhostPill` on `AuditFlowView.swift`/`ReceiptView.swift`).
//
// `pathConcreteBackdrop` was registered `mounted: false` in
// `ImagerySlot.swift` (Task 2) — flipped to `true` here, same discipline as
// this task's `howItWorksBackdrop`/`theDealBackdrop`.
//
// Entrance/routing: same posture as every other statement screen in this
// slice — one quiet opacity fade, `state.advance()`/`state.goBack()`
// unchanged (`nextScreen`/`previousScreen` both fall to the default
// rawValue±1 arm for `.pathConcrete`).

struct Screen6B_PathConcrete: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentRevealed = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            StatementScreen(slot: .pathConcreteBackdrop) {
                VStack(alignment: .leading, spacing: 16) {
                    StatementHeadline(CopyBank.PathConcrete.headline)
                    StatementSub(CopyBank.PathConcrete.sub(for: state.selectedMethod))
                }
            } cta: {
                continueCTA
            }

            backButton
        }
        .opacity(contentRevealed ? 1 : 0)
        .accessibilityHidden(!contentRevealed)
        .onAppear(perform: reveal)
    }

    private func reveal() {
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion)) {
            contentRevealed = true
        }
    }

    // MARK: - Back chevron (sibling overlay, top-leading — see
    // Screen2_Problem's matching comment for the derivation).

    private var backButton: some View {
        Button {
            state.goBack()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(TitheDark.ink80)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel("Back")
        .padding(.leading, 8)
        .padding(.top, 8)
    }

    // MARK: - CTA (filled pill, TitheDark family — see Screen1_Thesis's
    // matching comment for the color-token derivation from the node).

    private var continueCTA: some View {
        Button {
            state.advance()
        } label: {
            Text(CopyBank.PathConcrete.cta)
                .font(TitheType.ctaLabel15)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
    }
}

#Preview {
    Screen6B_PathConcrete()
        .environmentObject(OnboardingState())
}
