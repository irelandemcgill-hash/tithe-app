import SwiftUI

// MARK: - Core loop gate controls (UI 2.0 core-loop rebuild, spec §4.3/§4.6/§5)
//
// The two gate controls the exit chain hangs on: `SlideToCommit` (commitReview,
// §4.3 — lives beside `SlideToAct` in AppControls.swift, since that's the view
// it ports its drag/velocity/VoiceOver machinery from) and `HoldToConfirm`
// (exitPending, §4.6 — this file). Both delegate their threshold/timing state
// to a small pure, mutating-struct model (`SlideCommitModel` /
// `HoldConfirmModel`) so `CoreLoopControlsTests` can drive the 72% commit
// threshold and the 900ms hold duration directly, with no view or simulator
// involved. The models are value types — cheap to copy into `@State`, and a
// `release()`/`releaseEarly()`/fire latches so a stray gesture callback after
// the gate has already resolved can never re-fire or un-commit it.

// MARK: - SlideCommitModel

/// Progress/threshold model backing `SlideToCommit` (spec §4.3). The view
/// calls `update(fraction:)` continuously while dragging and `release()` on
/// drag end (or its VoiceOver custom-action equivalent) — this struct owns
/// the 72% commit math so XCTest can pin it without touching SwiftUI.
struct SlideCommitModel {
    /// Fraction of the track already crossed, 0...1. Reads 0 immediately
    /// after a below-threshold `release()` snaps it back.
    private(set) var fraction: Double = 0
    /// True once `fraction` has reached `threshold`. Drives the
    /// "Slide to commit" → "Release to commit" label swap (`label(default:release:)`).
    private(set) var pastThreshold: Bool = false
    /// True once `release()` has been called while `pastThreshold` was true.
    /// Latches — once set, `update`/`release` are no-ops.
    private(set) var committed: Bool = false

    /// Fraction of the track the knob must cross to commit. Locked at 72%
    /// per spec §4.3 — injectable only so tests can exercise other values
    /// without duplicating the model.
    let threshold: Double

    init(threshold: Double = 0.72) {
        self.threshold = threshold
    }

    /// Called continuously while dragging with the knob's current fraction
    /// of the track (0...1, clamped by the caller against the track width).
    mutating func update(fraction: Double) {
        guard !committed else { return }
        self.fraction = fraction
        self.pastThreshold = fraction >= threshold
    }

    /// Called on drag end (or the VoiceOver custom-action path). Commits if
    /// past threshold; otherwise snaps `fraction` back to zero — the
    /// visual "snap-back" the view animates.
    mutating func release() {
        guard !committed else { return }
        if pastThreshold {
            committed = true
        } else {
            fraction = 0
            pastThreshold = false
        }
    }

    /// Picks between the persistent track label and the past-threshold label
    /// — the swap the view renders ("Slide to commit" → "Release to commit",
    /// spec §4.3). A pure function so the swap itself is unit-testable
    /// without a view.
    func label(default defaultLabel: String, release releaseLabel: String) -> String {
        pastThreshold ? releaseLabel : defaultLabel
    }
}

// MARK: - HoldConfirmModel

/// Progress/timing model backing `HoldToConfirm` (spec §4.6). The view calls
/// `tick(elapsed:)` with the total held duration while the gesture is active
/// and `releaseEarly()` when the gesture ends before firing — this struct
/// owns the 900ms fire math so XCTest can pin it without a timer or a view.
struct HoldConfirmModel {
    /// 0...1 — how far through `duration` the current (or most recent) hold
    /// has progressed. Reset to 0 by `releaseEarly()`/`invalidate()` unless
    /// already fired.
    private(set) var progress: Double = 0
    /// True once `tick(elapsed:)` has observed `elapsed >= duration`.
    /// Latches — once set, `tick`/`releaseEarly`/`invalidate` are no-ops, so
    /// a lingering gesture callback after completion can't reset or re-fire
    /// the control.
    private(set) var fired: Bool = false

    /// Bumped by `invalidate()` — e.g. the hosting view disappearing
    /// mid-hold (a phase change dismissing the exit-chain cover this control
    /// lives on, for instance). `tick(elapsed:)` only advances/fires while
    /// `activeGeneration` matches `generation`; `invalidate()` desyncs them,
    /// so a `tick` call that arrives after invalidation — e.g. from a
    /// `DispatchQueue.asyncAfter` completion the view scheduled before the
    /// gesture was cancelled and could only best-effort cancel — can never
    /// fire against it. Starts equal so a fresh model ticks normally with no
    /// explicit `beginHold()` required.
    private(set) var generation: Int = 0
    private var activeGeneration: Int = 0

    /// Seconds the gesture must be held to fire. Locked at 900ms per spec
    /// §4.6, injectable (default 0.9) so a view config stays pinnable.
    let duration: Double

    init(duration: Double = 0.9) {
        self.duration = duration
    }

    /// Marks the start of a hold, resyncing to the current generation. The
    /// view calls this when the gesture begins — including a fresh press
    /// after a prior hold was cancelled by `invalidate()`. No-op once fired.
    mutating func beginHold() {
        guard !fired else { return }
        activeGeneration = generation
    }

    /// Called continuously while the hold gesture is active with the total
    /// elapsed hold time in seconds. Fires exactly at `elapsed >= duration`
    /// — but only for a hold whose generation hasn't been invalidated.
    mutating func tick(elapsed: Double) {
        guard !fired, activeGeneration == generation else { return }
        progress = duration > 0 ? min(elapsed / duration, 1) : 1
        if elapsed >= duration {
            fired = true
            progress = 1
        }
    }

    /// Called when the hold gesture ends before firing — resets `progress`
    /// to zero (the "release before 900ms" case, spec §4.6). No-op once
    /// already fired.
    mutating func releaseEarly() {
        guard !fired else { return }
        progress = 0
    }

    /// Cancels any hold in flight — bumps `generation` so a `tick` call that
    /// captured the prior generation (a scheduled completion callback the
    /// view could only best-effort cancel) can never fire against it, and
    /// resets the visible progress. Call when the hosting view disappears
    /// mid-hold. No-op once already fired (a completed hold can't be
    /// un-fired by a late disappearance).
    mutating func invalidate() {
        guard !fired else { return }
        generation += 1
        progress = 0
    }
}

// MARK: - Hold to confirm (UI 2.0 core-loop — exitPending's gate 2, §4.6)

/// The exitPending step-away gate: a transparent pill that fires only after a
/// full 900ms continuous hold — releasing early resets the rouge progress
/// fill to zero, so a member can't "flick" past it the way a tap or short
/// swipe would. Progress/timing state lives in `HoldConfirmModel` (above) so
/// XCTest drives the 900ms threshold without a timer or a view.
///
/// Rouge `rgba(211,41,41,0.5)` — `TitheColors.rouge.opacity(0.5)`, the exact
/// value the spec pins — is this control's ONLY sanctioned appearance in the
/// exit chain (spec §4.6): nothing else in the core-loop screens uses rouge.
struct HoldToConfirm: View {
    var label: String = "Hold to step away"
    let duration: Double
    let onConfirm: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: HoldConfirmModel
    /// Drives the visible fill width. Kept separate from `model.progress` so
    /// the fill can animate smoothly (`withAnimation(.linear(duration:))`)
    /// while the model stays a plain, non-animated value the timer callback
    /// updates in one shot at completion.
    @State private var visualProgress: CGFloat = 0
    /// Bumped on every press-down/release/cancel so a delayed completion
    /// callback from a superseded press can recognize it's stale and no-op.
    /// This is a VIEW-level convenience only, scoped to a single live view
    /// instance — the actual cross-lifetime guarantee (a hold can't fire
    /// after the view disappears) is `HoldConfirmModel`'s own generation
    /// counter, invalidated in `.onDisappear` below.
    @State private var pressToken = UUID()

    init(label: String = "Hold to step away", duration: Double = 0.9, onConfirm: @escaping () -> Void) {
        self.label = label
        self.duration = duration
        self.onConfirm = onConfirm
        _model = State(initialValue: HoldConfirmModel(duration: duration))
    }

    private let pillHeight: CGFloat = 52

    var body: some View {
        GeometryReader { geo in
            Capsule()
                .strokeBorder(TitheDark.hairline, lineWidth: 1)
                .background(alignment: .leading) {
                    Capsule()
                        .fill(TitheColors.rouge.opacity(0.5))
                        .frame(width: geo.size.width * visualProgress)
                        .allowsHitTesting(false)
                }
                .overlay(
                    Text(label)
                        .font(TitheType.body17)
                        .foregroundColor(TitheDark.ink)
                        .allowsHitTesting(false)
                )
                .contentShape(Capsule())
        }
        .frame(height: pillHeight)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in startHold() }
                .onEnded { _ in endHold() }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(.isButton)
        // VoiceOver users can't perform a timed hold gesture — the default
        // activation (double-tap) fires immediately, the accessible
        // equivalent SlideToAct establishes for its own non-drag path.
        .accessibilityAction { performHoldViaVoiceOver() }
        // The hosting screen can be torn down mid-hold from OUTSIDE this
        // view's own gesture — e.g. a phase change dismissing the cover this
        // control lives on in the exit chain, with no `.onEnded` ever
        // firing. Without this, the `DispatchQueue.asyncAfter` completion
        // `startHold()` schedules below would still land after `duration`
        // and fire `onConfirm()` against a dead call site. `invalidate()`
        // desyncs the model's generation so that completion's `tick` call
        // becomes a guaranteed no-op even though it still runs.
        .onDisappear { cancelHold() }
    }

    private func startHold() {
        guard !model.fired, visualProgress == 0 else { return }
        model.beginHold()
        let token = UUID()
        pressToken = token
        withAnimation(reduceMotion ? nil : .linear(duration: duration)) {
            visualProgress = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            guard pressToken == token, !model.fired else { return }
            model.tick(elapsed: duration)
            fire()
        }
    }

    private func endHold() {
        guard !model.fired else { return }
        pressToken = UUID() // invalidates any in-flight completion callback
        model.releaseEarly()
        withAnimation(reduceMotion ? nil : AppMotion.snapBack) {
            visualProgress = 0
        }
    }

    /// The disappearance path: unlike `endHold()`, there is no gesture-end
    /// event to hang this on, so it runs from `.onDisappear` instead.
    /// `model.invalidate()` is the real guarantee (guards `tick` even if a
    /// scheduled completion still runs); resetting `pressToken`/
    /// `visualProgress` is just tidy state for a view instance that might
    /// still be alive (e.g. scrolled off-screen, not actually deallocated).
    private func cancelHold() {
        guard !model.fired else { return }
        pressToken = UUID()
        model.invalidate()
        visualProgress = 0
    }

    private func fire() {
        visualProgress = 1
        TitheHaptics.holdComplete()
        onConfirm()
    }

    private func performHoldViaVoiceOver() {
        guard !model.fired else { return }
        model.beginHold()
        model.tick(elapsed: duration)
        visualProgress = 1
        fire()
    }
}
