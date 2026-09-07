import SwiftUI

// MARK: - TitheConfirmAccessibility
//
// H-1 (whole-branch review, 2026-09-07). The assistive vocabulary shared by
// the three drag-only confirm controls — `TitheHoldButton` (hold to confirm),
// `TitheSlideToCommit` (slide to commit) and `TitheKnobConfirm` (knob to
// confirm). None of these strings has a prototype source: the `.dc.html`
// corpus carries exactly one accessibility string (`aria-label="Back"` on the
// onboarding spine's back button), so the copy law's "reproduce the prototype
// verbatim" has nothing to reproduce here. They are written to the voice law
// instead — state the act, never judge the person; no banned word, no em dash,
// no exclamation point, no emoji — and kept in ONE place so a second control
// cannot mint a third phrasing.
enum TitheConfirmAccessibility {
    /// Hint for the 900ms hold controls.
    static let holdHint = "Double tap to confirm."
    /// Hint for the slide-to-commit control.
    static let slideHint = "Double tap to commit."
    /// The named custom action, so VoiceOver's rotor lists it explicitly and
    /// the control is reachable even where the default activate is consumed.
    static let confirmActionName = "Confirm"
    static let commitActionName = "Commit"

    /// The control's progress, as a VoiceOver value.
    ///
    /// `nil` below `progressFloor` — an idle control announcing "0 percent"
    /// on every focus is noise, and the assistive path goes idle → complete
    /// with no intermediate state. A value appears only once a touch drag has
    /// actually moved the control, which is the only way to reach one.
    static func progressValue(for progress: Double) -> String? {
        guard progress > progressFloor else { return nil }
        let percent = Int((min(max(progress, 0), 1) * 100).rounded())
        return "\(percent) percent"
    }

    static let progressFloor: Double = 0.001
}

// MARK: - TitheHoldButton
//
// Redesign primitive #2 (`_claude_code/03-PRIMITIVES.md` §2). Hold-to-confirm
// for step-away and destructive actions: 900ms hold, a progress fill sweeping
// left→right behind the label, early release cancels with a 200ms drain,
// completion fires exactly once with `TitheHaptics.Feel.consequence`. Same
// 58pt Capsule geometry as `TithePillButton`.
//
// DIVERGENCE (reported, not resolved — see the Task 3 report): 03-PRIMITIVES
// specifies the fill as `skye` at 0.22, which this file implements as the
// primitive's own default. `screens/00-SHELL.md`'s `hold` content block
// (the decision-screen "step away" composite) instead describes
// `rgba(211,41,41,0.5)` (rouge @ 0.5) for that specific screen usage. Task 3's
// brief scopes 00-SHELL as authoritative for TitheGroundScreen /
// TitheStatementScreen / TitheDecisionScreen's own layers and content-region
// metrics, not for this primitive's internal fill — so `fillColor`/
// `fillOpacity` are exposed as parameters (default skye @ 0.22 per
// 03-PRIMITIVES) so a screen can override to the shell's rouge tone once the
// founder resolves which document wins.
struct TitheHoldButton: View {

    let title: String
    /// The capsule's RESTING fill, behind the sweep. Default `.clear` — every
    /// pre-Phase-10 call site draws a transparent pill, per 00-SHELL's `hold`
    /// block ("a 58pt transparent pill whose fill sweeps ... left to right").
    ///
    /// Phase 10 adds the parameter for `setDelete`, whose CTA is not
    /// transparent: `Tithe Prototype.dc.html:1537` gives it
    /// `ctaBg: '#D32929', ctaInk: '#FAF8F0'` — a ROUGE-FILLED pill, which
    /// `reference/setDelete.png` shows plainly and which `screens/10-settings.md`
    /// calls "the second and last sanctioned rouge fill in the app". "Add the
    /// parameter" per 03-PRIMITIVES' own guidance, not a second hold button.
    var baseFill: Color = .clear
    var fillColor: Color = TitheColors.skye
    var fillOpacity: Double = Metrics.defaultFillOpacity
    /// Label ink. Default full-strength `creamInk` preserves every existing
    /// call site byte-for-byte. Phase 6 adds the parameter because 00-SHELL's
    /// own `hold` block draws the label at `inkSoft`
    /// (`Tithe Prototype.dc.html:401`: the inner div sets
    /// `color:{{ inkSoft }}`, inheriting the button's `font-weight:700` and
    /// overriding only the size to 16). "Add the parameter" per
    /// `03-PRIMITIVES.md`'s own guidance, not a hand-rolled second button.
    var labelInk: Color = TitheColors.creamInk
    var width: CGFloat? = nil
    let onComplete: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0
    @State private var state = HoldState()
    @State private var completionWorkItem: DispatchWorkItem?

    init(
        _ title: String,
        baseFill: Color = .clear,
        fillColor: Color = TitheColors.skye,
        fillOpacity: Double = Metrics.defaultFillOpacity,
        labelInk: Color = TitheColors.creamInk,
        width: CGFloat? = nil,
        onComplete: @escaping () -> Void
    ) {
        self.title = title
        self.baseFill = baseFill
        self.fillColor = fillColor
        self.fillOpacity = fillOpacity
        self.labelInk = labelInk
        self.width = width
        self.onComplete = onComplete
    }

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(baseFill)
            GeometryReader { geo in
                fillColor.opacity(fillOpacity)
                    .frame(width: geo.size.width * progress)
            }
            .clipShape(Capsule())
            Text(title)
                .font(TitheTypography.ctaLabel)
                .tracking(TitheTypography.RedesignTracking.ctaLabel)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .foregroundStyle(labelInk)
                .titheLineBox(.ctaLabel)
        }
        .frame(maxWidth: width == nil ? .infinity : nil)
        .frame(width: width, height: Metrics.height)
        .clipShape(Capsule())
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in beginHold() }
                .onEnded { _ in endHold() }
        )
        // H-1 (whole-branch review, 2026-09-07). Before this, the ONLY
        // interaction was the `DragGesture` above. VoiceOver does not
        // synthesise a drag for a double-tap activation, so `beginHold()`
        // never fired and this control was INERT under VoiceOver — on
        // `exitPending` ("Hold to step away"), `setDelete` ("Hold to delete")
        // and the `habHold` variants. The `.isButton` trait promised an
        // activation the control did not implement.
        //
        // The 900ms hold's INTENT is "a deliberate act, never an accident".
        // That intent is honoured here by requiring an explicit assistive
        // ACTION — VoiceOver's own activate, or the named custom action —
        // and NOT by adding a `TapGesture`: the touch path is byte-unchanged,
        // a stray tap still does nothing, and `HoldState` still fires
        // `onComplete` exactly once per confirmation.
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(title)
        .accessibilityHint(TitheConfirmAccessibility.holdHint)
        .accessibilityValue(TitheConfirmAccessibility.progressValue(for: Double(progress)) ?? "")
        .accessibilityAction { confirmFromAssistiveAction() }
        .accessibilityAction(named: Text(TitheConfirmAccessibility.confirmActionName)) { confirmFromAssistiveAction() }
    }

    /// The assistive activation path (H-1). Runs the SAME one-shot
    /// `HoldState` contract the timed hold runs, so "completion fires exactly
    /// once" is one machine, not two.
    private func confirmFromAssistiveAction() {
        guard state.confirmWithoutHold() else { return }
        completionWorkItem?.cancel()
        completionWorkItem = nil
        progress = 0
        TitheHaptics.play(.consequence)
        onComplete()
    }

    private func beginHold() {
        guard !state.isHolding else { return }
        state.begin()

        withAnimation(TitheAnimation.motion(.linear(duration: Metrics.holdDuration), reduceMotion: reduceMotion)) {
            progress = 1
        }

        let workItem = DispatchWorkItem { fireCompletionIfNeeded() }
        completionWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + Metrics.holdDuration, execute: workItem)
    }

    private func endHold() {
        guard state.isHolding else { return }
        let alreadyCompleted = state.didComplete
        state.release()
        completionWorkItem?.cancel()
        completionWorkItem = nil

        guard !alreadyCompleted else { return }
        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.releaseDrainDuration), reduceMotion: reduceMotion)) {
            progress = 0
        }
    }

    private func fireCompletionIfNeeded() {
        guard state.complete() else { return }
        TitheHaptics.play(.consequence)
        onComplete()
    }

    // MARK: - HoldState
    //
    // Pure state machine extracted from the view so the "completion fires
    // exactly once" contract is pinnable without driving a live gesture or
    // SwiftUI rendering.
    struct HoldState: Equatable {
        private(set) var isHolding = false
        private(set) var didComplete = false

        mutating func begin() {
            isHolding = true
            didComplete = false
        }

        /// Returns `true` exactly once per hold — the single completion fire.
        /// Returns `false` if not currently holding, or already completed.
        @discardableResult
        mutating func complete() -> Bool {
            guard isHolding, !didComplete else { return false }
            didComplete = true
            return true
        }

        mutating func release() {
            isHolding = false
        }

        /// One discrete confirmation with NO hold phase — the assistive
        /// activation path (H-1). Returns `true` exactly once per call, and
        /// leaves the machine idle, so an assistive confirm can neither
        /// double-fire nor strand `isHolding` true for the touch path.
        ///
        /// Named mutant target: `return complete()` → `return false`
        /// (`HoldControlAccessibilityTests` and
        /// `testHoldStateAssistiveConfirmFiresExactlyOnceAndLeavesTheMachineIdle`).
        @discardableResult
        mutating func confirmWithoutHold() -> Bool {
            begin()
            let fired = complete()
            release()
            return fired
        }
    }

    // MARK: - Metrics
    enum Metrics {
        static let height: CGFloat = TitheLayout.ctaHeight
        /// "900ms" hold-to-confirm duration. Named mutant target (Phase 0
        /// plan): 900 → 500 must fail the pin test below.
        static let holdDuration: Double = 0.9
        /// "the fill drains in 200ms" on early release.
        static let releaseDrainDuration: Double = 0.2
        /// "in `skye` at 0.22" — the primitive's own default fill opacity.
        static let defaultFillOpacity: Double = 0.22
    }
}

#Preview("Dark") {
    VStack(spacing: 16) {
        TitheHoldButton("Hold to step away") {}
        TitheHoldButton("Hold to delete", fillColor: TitheColors.rouge, fillOpacity: 0.5) {}
    }
    .padding(24)
    .background(TitheColors.ground)
}
