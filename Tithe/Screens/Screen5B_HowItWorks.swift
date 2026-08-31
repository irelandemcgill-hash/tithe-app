import SwiftUI

// MARK: - Screen 5B — How It Works (Onboarding Redesign Task 5, spec §3/§4)
//
// Rebuilt on the shared `StatementScreen` scaffold: the full-bleed
// `howItWorksBackdrop` photo ground, replacing the shipped mist-ground
// card list that named the three redirect paths (their old verb labels,
// one card per method) BEFORE the fork — a content-model contradiction the
// recon doc flagged (`scratchpad/onboarding-redesign-recon.md`: "shipped
// names paths before the fork"). The node (`Tithe Prototype.dc.html`, case
// 'howItWorks') carries no path vocabulary at all: one headline plus three
// numbered, path-agnostic steps. `StatementStepsList` (Task 3's scaffold,
// built for exactly this shape) renders them.
//
// That shared card component's usage is removed HERE ONLY — the component
// itself stays. Grepped before touching it (brief's own instruction): the
// component is still live on the fork's own path-selection screen (a later
// task's scope) and on the Future rail's account-linking screen — both
// depend on it, so it is not deleted, not even touched. See the shipped
// `git log` diff of this file for its prior name and call sites; deliberately
// not spelled out here so this comment cannot itself satisfy a source-scan
// pin meant to catch the literal regressing back into the CODE.
//
// `howItWorksBackdrop` was registered `mounted: false` in `ImagerySlot.swift`
// (Task 2, registry-only) — flipped to `true` here, same discipline as
// `problemBackdrop`/`taglineBackdrop` in Task 4.
//
// CRITICAL PIN (brief): a banned-vocab sweep holds this screen path-agnostic
// — no path name and no per-method state read may appear here at all. The
// fork (the screen immediately after this one) hasn't run yet at this point
// in the flow (`OnboardingState.swift`'s sequence table), so there is no
// chosen path to reference in the first place.
//
// Entrance: one quiet opacity fade, same posture as Screen2_Problem/
// Screen4_Tagline. Respects Reduce Motion.
//
// Routing UNCHANGED: `state.advance()` / `state.goBack()`, the same calls
// the shipped screen made. `OnboardingScreen.howItWorks.showsBackButton` is
// `true`; `nextScreen(after: .howItWorks)` falls to the default arm ->
// `.redirect`; `previousScreen(before: .howItWorks)` is explicit ->
// `.tagline` (skips the cut `.intent`). Same back-chevron sibling-overlay
// pattern as Problem/Tagline.

struct Screen5B_HowItWorks: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentRevealed = false

    private static let steps: [StatementStep] = [
        StatementStep(number: 1, text: CopyBank.HowItWorks.step1),
        StatementStep(number: 2, text: CopyBank.HowItWorks.step2),
        StatementStep(number: 3, text: CopyBank.HowItWorks.step3),
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            StatementScreen(slot: .howItWorksBackdrop) {
                VStack(alignment: .leading, spacing: 16) {
                    StatementHeadline(CopyBank.HowItWorks.headline)
                    StatementStepsList(Self.steps)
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
            Text(CopyBank.HowItWorks.cta)
                .font(TitheType.ctaLabel15)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
    }
}

#Preview {
    Screen5B_HowItWorks()
        .environmentObject(OnboardingState())
}
