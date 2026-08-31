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
// method is chosen (`Screen6_Redirect.swift`) — this screen never actually
// renders the nil branch in the shipped flow.
//
// `CommitmentCover`/`GhostPill` usage removed here — both components stay
// (grepped: `CommitmentCover` is still live on `Screen13_Paywall.swift`,
// `GhostPill` on `AuditFlowView.swift`/`ReceiptView.swift`).
//
// `pathConcreteBackdrop` was registered `mounted: false` in
// `ImagerySlot.swift` (Task 2) — flipped to `true` here, same discipline as
// this task's `howItWorksBackdrop`/`theDealBackdrop`.
//
// Entrance/back-chevron/CTA chrome: `StatementChrome` (Onboarding Redesign
// Task 6, review follow-up) — see Screen1_Thesis's matching comment for the
// extraction rationale. `onBack: state.goBack` / routing otherwise
// unchanged (`nextScreen`/`previousScreen` both fall to the default
// rawValue±1 arm for `.pathConcrete`).

struct Screen6B_PathConcrete: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        StatementChrome(onBack: { state.goBack() }) {
            StatementScreen(slot: .pathConcreteBackdrop) {
                VStack(alignment: .leading, spacing: 16) {
                    StatementHeadline(CopyBank.PathConcrete.headline)
                    StatementSub(CopyBank.PathConcrete.sub(for: state.selectedMethod))
                }
            } cta: {
                StatementContinueCTA(title: CopyBank.PathConcrete.cta, action: { state.advance() })
            }
        }
    }
}

#Preview {
    Screen6B_PathConcrete()
        .environmentObject(OnboardingState())
}
