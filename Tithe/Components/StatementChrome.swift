import SwiftUI

// MARK: - StatementChrome (Onboarding Redesign, Task 6 — review follow-up)
//
// Controller review of Task 5 flagged that five `StatementScreen` consumers
// (Screen1_Thesis, Screen2_Problem, Screen4_Tagline, Screen5B_HowItWorks,
// Screen6B_PathConcrete) had each hand-rolled the SAME three-piece
// boilerplate around their own content: an optional back chevron (TitheDark
// family, 44x44 target, `PressOpacityStyle` 0.6 — Screen1_Thesis is the one
// entry screen with none), a filled "Continue" CTA (TitheDark.blue /
// inkOnBlue, `PressOpacityStyle` 0.85), and the shared entrance posture (one
// quiet opacity fade, reduce-motion aware, `TitheAnimation.slow` — the same
// posture `SessionCompleteView` established for this exact scrim family).
// This file is that extraction — ZERO visual change, every consumer
// retargeted onto it in the same commit.
//
// `StatementChrome` itself does not assume `StatementScreen` — it wraps
// whatever `background` the caller hands it (typically a `StatementScreen`
// instance, but not necessarily) with the back-chevron overlay and the
// reveal fade. That is deliberate: the fork (OB-3, this same task) needs the
// identical back-chevron/reveal posture but explicitly does NOT go through
// `StatementScreen` (`StatementScreen.swift`'s own file-header refusal — "a
// screen with a genuinely different grammar... gets its own layout"), so
// `StatementBackButton` and `StatementContinueCTA` below are their own
// standalone views the fork reuses directly, and `StatementChrome` stays
// generic over its background rather than hard-coding the scaffold.

struct StatementChrome<Background: View>: View {

    /// nil on the one entry screen with no back control (Screen1_Thesis).
    var onBack: (() -> Void)? = nil

    /// The screen's own ground + content column (typically a
    /// `StatementScreen(slot:) { ... } cta: { ... }` call) — this wrapper
    /// owns only the back-chevron overlay and the reveal fade, never the
    /// background's own layout.
    @ViewBuilder let background: () -> Background

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var contentRevealed = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            background()

            if let onBack {
                StatementBackButton(action: onBack)
            }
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
}

// MARK: - StatementBackButton (sibling overlay, top-leading)
//
// TitheDark family, the same 44x44 target and `PressOpacityStyle
// (pressedOpacity: 0.6)` the house `PageHeader`/`CommitPathsView.headerRow`
// chevrons already use — transcribed verbatim from the five consumers this
// replaces. Standalone (not private to `StatementChrome`) so the fork (OB-3)
// can reuse the exact same control despite not going through
// `StatementChrome`'s `StatementScreen`-shaped background.

struct StatementBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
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
}

// MARK: - StatementContinueCTA (filled pill, TitheDark family)
//
// `TitheType.ctaLabel17` on `TitheDark.blue`/`inkOnBlue`, sentence case, not
// tracked caps — the same posture `SessionCompleteView.doneButton` and
// `ExitConfirmView`'s filled CTA hold for this same token pair, transcribed
// verbatim from the five consumers this replaces. `isEnabled` defaults to
// `true`, which renders EXACTLY as every existing call site did (none of
// the five needed a disabled state) — the fork (OB-3) is the first caller
// to pass `isEnabled: false` while no path is yet chosen.
//
// Font retargeted `ctaLabel15` -> `ctaLabel17` (Task 18(b), §L.1/§L.2,
// 2026-09-01). The task brief named six screens (thesis/problem/tagline/
// howItWorks/pathConcrete/fork); a full `grep` of every call site (house
// method: enumerate every call site before trusting a scope claim) found
// FIFTEEN, across ten files — the six named (one call each) plus
// `AuditFlowView` (five calls: introStep/platforms/commitments/ratings/
// noted), `Screen8_AppSelection` (two calls), `Screen14_Celebration` (one
// call), and `ReAuthorizationModalView` (one call). CORRECTED 2026-09-01
// (Task 18 review, Finding 2): this comment originally said "SIXTEEN" —
// `grep -rn "StatementContinueCTA(" Tithe/ --include="*.swift" | wc -l`
// returns 15, not 16; the miscount cascaded into `task-18-report.md`'s "21
// real call sites" total, corrected there to 20. Verified each ADDITIONAL
// consumer individually against its own node before retargeting the
// shared component (same discipline this task applies everywhere else):
// `node-auditIntro/-auditPlatforms/-auditCommitments/-auditRatings/
// -auditNoted/-appSelection/-celebration/-gateScreenTime.html` all render
// their primary CTA at the identical 17px/700/0.02em grammar
// (`data-dc-tpl="261"`) as the six named screens — a genuinely universal
// primary-pill treatment across the whole "All Flows" drop, not a
// coincidence scoped to the six the brief happened to name. This one
// retarget therefore correctly fixes all fifteen call sites at once.

struct StatementContinueCTA: View {
    let title: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            guard isEnabled else { return }
            action()
        } label: {
            Text(title)
                .font(TitheType.ctaLabel17)
                .tracking(TitheType.Tracking.ctaLabel17)
                .foregroundColor(isEnabled ? TitheDark.inkOnBlue : TitheDark.inkOnBlue.opacity(0.6))
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(isEnabled ? TitheDark.blue : TitheDark.blue.opacity(0.4), in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .disabled(!isEnabled)
    }
}
