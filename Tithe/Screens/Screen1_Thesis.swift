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
// Entrance: one quiet opacity fade for the whole content stack, the same
// posture `SessionCompleteView` uses for this exact scrim family ("stated,
// never staged in phases") — the new content is one headline and one CTA,
// not three staggered reveals. Respects Reduce Motion via `TitheAnimation
// .motion`.
//
// Routing UNCHANGED (spec §7's own refusal: "never touch routing").
// `state.advance()` on the CTA is the same call the shipped screen made.
// `OnboardingScreen.thesis.showsBackButton` is `false` (entry screen) and
// the node's own `back: false` agrees — no back control here.

struct Screen1_Thesis: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentRevealed = false

    var body: some View {
        StatementScreen(slot: .welcomeBackdrop) {
            StatementHeadline(CopyBank.Thesis.headline)
        } cta: {
            continueCTA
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

    // MARK: - CTA (filled pill, TitheDark family — matches the node's
    // default dark-ground CTA colors, ctaBg #A8C8E6 / ctaInk #1E1515,
    // exactly `TitheDark.blue`/`TitheDark.inkOnBlue`; sentence case, not
    // tracked caps, same posture `SessionCompleteView.doneButton` and
    // `ExitConfirmView`'s filled CTA hold for this same token pair).

    private var continueCTA: some View {
        Button {
            state.advance()
        } label: {
            Text(CopyBank.Thesis.cta)
                .font(TitheType.ctaLabel15)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
    }
}

#Preview {
    Screen1_Thesis()
        .environmentObject(OnboardingState())
}
