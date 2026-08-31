import SwiftUI

// MARK: - Screen 1 — Thesis (Onboarding Redesign Task 4, spec §3/§4)
//
// Rebuilt on the shared `StatementScreen` scaffold (Task 3): the full-bleed
// `welcomeBackdrop` photo ground, a `Thirds.lower`-anchored headline, and one
// filled "Continue" CTA — the same photo-statement grammar every other node
// in `Tithe Prototype.dc.html`'s `statement: true` family shares. Copy is the
// node's own verbatim (case 'thesis'): headline only, no sub, no eyebrow —
// the shipped v2 screen's extra promise-register sub line and its
// no-account-needed reassurance eyebrow neither one exists on the node, and
// both are DROPPED here (spec §3: "thesis drops the shipped extra
// sub/eyebrow"). The shipped CTA "Begin" is likewise replaced with the
// node's own "Continue", matching problem/tagline's CTA and the shared
// statement grammar.
//
// The pearl→graphite hero, wordmark lockup, and staggered multi-line reveal
// belonged to the pre-redesign "Welcome" treatment; none of it survives in
// the node's markup — every `statement: true` node renders through ONE
// shared block (photo + headline [+ sub] + button), and none of them carries
// a wordmark/monogram field (`ImagerySlot.swift`'s own registry note on the
// eight statement slots; verified against the node objects directly).
//
// `welcomeBackdrop` is the SAME slot the pre-redesign screen already
// rendered (`ImagerySlot.swift`'s "welcomeBackdrop LIVE... Screen1_Thesis"
// note) — "re-pointed" (task brief) means this scaffold now composes it,
// not a new slot; `mounted` was already `true` and stays that way.
//
// Entrance/back-chevron/CTA chrome: `StatementChrome` (Onboarding Redesign
// Task 6, review follow-up) — the one quiet opacity fade
// (`TitheAnimation.slow`, Reduce Motion aware) and `StatementContinueCTA`
// this screen shares byte-for-byte with the other four `StatementScreen`
// consumers, extracted out of five near-identical hand rolls. No `onBack`
// here (entry screen — `OnboardingScreen.thesis.showsBackButton` is `false`
// and the node's own `back: false` agrees).
//
// Routing UNCHANGED (spec §7's own refusal: "never touch routing").
// `state.advance()` on the CTA is the same call the shipped screen made.

struct Screen1_Thesis: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        StatementChrome {
            StatementScreen(slot: .welcomeBackdrop) {
                StatementHeadline(CopyBank.Thesis.headline)
            } cta: {
                StatementContinueCTA(title: CopyBank.Thesis.cta, action: { state.advance() })
            }
        }
    }
}

#Preview {
    Screen1_Thesis()
        .environmentObject(OnboardingState())
}
