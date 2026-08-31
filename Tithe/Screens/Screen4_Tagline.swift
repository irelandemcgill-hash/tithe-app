import SwiftUI

// MARK: - Screen 4 — Tagline (Onboarding Redesign Task 4, spec §3/§4)
//
// Rebuilt on the shared `StatementScreen` scaffold: the full-bleed
// `taglineBackdrop` photo ground — replacing the shipped flat
// `AppGradient.slate` ground, one of the scaffold's seven target nodes
// (spec §4) — one headline, one filled "Continue" CTA.
//
// Copy is UNCHANGED — the shipped headline ("With Tithe, you get to set
// the price.") already matched the node's own verbatim string (spec §3:
// "tagline headline already matches"); only the surrounding structure
// (photo ground, scaffold, CTA chrome) moves onto the new grammar.
//
// `taglineBackdrop` was registered `mounted: false` in `ImagerySlot.swift`
// (Task 2, registry-only) — flipped to `true` here, same discipline as
// `problemBackdrop` in this same task (`ImagerySlotTests` retargeted
// accordingly).
//
// COPY DECISION HISTORY (2026-07-27), preserved from the prior file for the
// record — nothing in this trail changes with the rebuild, since v3 is the
// node's own line:
//   v1 "For those who know what their attention is worth." — restated
//      Screen2_Problem's old line almost verbatim; four consecutive
//      screens ran price/worth.
//   v2 "For those who notice their attention slipping." — kept the
//      "For those who…" identity frame, resolved repetition by swapping
//      vocabulary.
//   v3 (current, founder ruling PM, and the node's own line) "With Tithe,
//      you get to set the price."
//
// Collision guard carried forward: do NOT open with "Your attention has…"
// — Screen1_Thesis's own node headline is "Your attention has a price." at
// zero distance from this screen in the flow.
//
// Entrance/back-chevron/CTA chrome: `StatementChrome` (Onboarding Redesign
// Task 6, review follow-up) — see Screen1_Thesis's matching comment for the
// extraction rationale. `onBack: state.goBack` reproduces the sibling
// overlay this screen always had
// (`OnboardingScreen.tagline.showsBackButton` is `true`).
//
// Routing UNCHANGED: `state.advance()` / `state.goBack()` are the same
// calls the shipped screen made.

struct Screen4_Tagline: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        StatementChrome(onBack: { state.goBack() }) {
            StatementScreen(slot: .taglineBackdrop) {
                StatementHeadline(CopyBank.Tagline.headline)
            } cta: {
                StatementContinueCTA(title: CopyBank.Tagline.cta, action: { state.advance() })
            }
        }
    }
}

#Preview {
    Screen4_Tagline()
        .environmentObject(OnboardingState())
}
