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
// Entrance: one quiet opacity fade for the whole content stack, same
// posture as `Screen1_Thesis`'s rebuild and `SessionCompleteView`'s
// precedent. Respects Reduce Motion.
//
// Routing UNCHANGED: `state.advance()` / `state.goBack()` are the same
// calls the shipped screen made. `OnboardingScreen.problem.showsBackButton`
// is `true`, and the node's own markup agrees (no `back: false` on this
// node, so the design tool's `showBack: d.back !== false` default holds) —
// a back chevron is composed here as a sibling overlay, since the
// scaffold's content/CTA column starts low on the frame and top chrome is
// not part of that column (same posture `CommitPathsView.headerRow` holds
// for its own TitheDark-token back chevron).

struct Screen2_Problem: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentRevealed = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            StatementScreen(slot: .problemBackdrop) {
                VStack(alignment: .leading, spacing: 16) {
                    StatementHeadline(CopyBank.Problem.headline)
                    StatementSub(CopyBank.Problem.sub)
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

    // MARK: - Back chevron (sibling overlay, top-leading — TitheDark family,
    // same 44x44 target and `PressOpacityStyle(pressedOpacity: 0.6)` the
    // house `PageHeader`/`CommitPathsView.headerRow` chevrons already use).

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
            Text(CopyBank.Problem.cta)
                .font(TitheType.ctaLabel15)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
    }
}

#Preview {
    Screen2_Problem()
        .environmentObject(OnboardingState())
}
