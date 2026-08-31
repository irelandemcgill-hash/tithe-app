import SwiftUI

// MARK: - Screen 2 — Problem (Onboarding Redesign Task 4, spec §3/§4)
//
// Rebuilt on the shared `StatementScreen` scaffold: the full-bleed
// `problemBackdrop` photo ground — replacing the shipped campaign-RED flat
// gradient, one of the scaffold's seven target nodes (spec §4: "problem ...
// → full-bleed photo statement grammar") — a headline, a NEW sub line, and
// one filled "Continue" CTA.
//
// Copy is the node's own verbatim (`Tithe Prototype.dc.html`, case
// 'problem'): the shipped screen ran TWO headline-register lines split
// across an indictment and its object, with no distinct sub register at
// all; the node instead carries ONE headline plus a DISTINCT sub-register
// line — spec §3's "problem gains its sub line".
//
// `problemBackdrop` was registered `mounted: false` in `ImagerySlot.swift`
// (Task 2, registry-only) — flipped to `true` here in the same change that
// mounts it, the discipline that file's own doc comment calls for
// (`ImagerySlotTests` retargeted accordingly, same commit).
//
// Entrance/back-chevron/CTA chrome: `StatementChrome` (Onboarding Redesign
// Task 6, review follow-up) — see Screen1_Thesis's matching comment for the
// extraction rationale. `onBack: state.goBack` reproduces the sibling
// overlay this screen always had
// (`OnboardingScreen.problem.showsBackButton` is `true`, and the node's own
// markup agrees — no `back: false` on this node).
//
// Routing UNCHANGED: `state.advance()` / `state.goBack()` are the same
// calls the shipped screen made.

struct Screen2_Problem: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        StatementChrome(onBack: { state.goBack() }) {
            StatementScreen(slot: .problemBackdrop) {
                VStack(alignment: .leading, spacing: 16) {
                    StatementHeadline(CopyBank.Problem.headline)
                    StatementSub(CopyBank.Problem.sub)
                }
            } cta: {
                StatementContinueCTA(title: CopyBank.Problem.cta, action: { state.advance() })
            }
        }
    }
}

#Preview {
    Screen2_Problem()
        .environmentObject(OnboardingState())
}
