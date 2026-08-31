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
// Entrance: one quiet opacity fade, same posture as Screen1/Screen2's
// rebuilds. Respects Reduce Motion.
//
// Routing UNCHANGED: `state.advance()` / `state.goBack()` are the same
// calls the shipped screen made. `OnboardingScreen.tagline.showsBackButton`
// is `true`, matching the node's own markup (no `back: false`) — same back
// chevron treatment as `Screen2_Problem`'s rebuild.

struct Screen4_Tagline: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentRevealed = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            StatementScreen(slot: .taglineBackdrop) {
                StatementHeadline(CopyBank.Tagline.headline)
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
            Text(CopyBank.Tagline.cta)
                .font(TitheType.ctaLabel15)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
    }
}

#Preview {
    Screen4_Tagline()
        .environmentObject(OnboardingState())
}
