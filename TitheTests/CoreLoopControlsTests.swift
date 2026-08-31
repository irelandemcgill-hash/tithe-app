import XCTest
@testable import Tithe

// MARK: - CoreLoopControlsTests
//
// Task 3 of the core-loop rebuild (spec §4.3 SlideToCommit, §4.6 HoldToConfirm,
// §5 gestures). Drives the two pure/observable gate models directly — no view,
// no simulator — so the 72% commit threshold and the 900ms hold timing are
// pinned as fast, deterministic unit tests. `SlideToCommit`/`HoldToConfirm`
// (Tithe/Components/AppControls.swift + CoreLoopControls.swift) bind to these
// models; this file never touches the views.
final class CoreLoopControlsTests: XCTestCase {

    // MARK: - SlideCommitModel — 72% threshold + snap-back (brief Step 1)

    func testSlideCommitThreshold() {
        var m = SlideCommitModel()
        m.update(fraction: 0.719); XCTAssertFalse(m.pastThreshold)
        m.update(fraction: 0.72);  XCTAssertTrue(m.pastThreshold)
        m.release();               XCTAssertTrue(m.committed)

        var s = SlideCommitModel()
        s.update(fraction: 0.71)
        s.release()
        XCTAssertFalse(s.committed)
        XCTAssertEqual(s.fraction, 0, "snap-back")
    }

    /// A release before ever crossing the threshold must not commit, and the
    /// visual fraction must snap fully back to zero (not just "not committed").
    func testSlideCommitReleaseBeforeThresholdSnapsBack() {
        var m = SlideCommitModel()
        m.update(fraction: 0.5)
        XCTAssertFalse(m.pastThreshold)
        m.release()
        XCTAssertFalse(m.committed)
        XCTAssertEqual(m.fraction, 0)
    }

    /// Once committed, further `update`/`release` calls are no-ops — a second
    /// drag on an already-fired control can't un-commit or re-fire it.
    func testSlideCommitIsLatchedAfterCommit() {
        var m = SlideCommitModel()
        m.update(fraction: 0.72)
        m.release()
        XCTAssertTrue(m.committed)

        m.update(fraction: 0.1)
        XCTAssertTrue(m.committed, "commit must latch")
        XCTAssertNotEqual(m.fraction, 0.1, "a committed control ignores further drag updates")
    }

    // MARK: - SlideCommitModel — label swap driven by `pastThreshold`

    func testSlideCommitLabelSwapsPastThreshold() {
        var m = SlideCommitModel()
        XCTAssertEqual(m.label(default: "Slide to commit", release: "Release to commit"), "Slide to commit")

        m.update(fraction: 0.719)
        XCTAssertEqual(m.label(default: "Slide to commit", release: "Release to commit"), "Slide to commit")

        m.update(fraction: 0.72)
        XCTAssertEqual(m.label(default: "Slide to commit", release: "Release to commit"), "Release to commit")
    }

    // MARK: - HoldConfirmModel — 900ms timing + release-reset (brief Step 1)

    func testHoldConfirmTiming() {
        var h = HoldConfirmModel(duration: 0.9)
        h.tick(elapsed: 0.899); XCTAssertFalse(h.fired)
        h.tick(elapsed: 0.9);   XCTAssertTrue(h.fired)

        var r = HoldConfirmModel(duration: 0.9)
        r.tick(elapsed: 0.5)
        r.releaseEarly()
        XCTAssertEqual(r.progress, 0, "release resets")
    }

    /// The default duration (used when the view doesn't override it) must be
    /// exactly 900ms per spec §4.6 — pinning this guards the "duration
    /// injectable (default 0.9)" requirement from silently drifting.
    func testHoldConfirmDefaultDurationIsNineHundredMilliseconds() {
        let h = HoldConfirmModel()
        XCTAssertEqual(h.duration, 0.9)
    }

    /// Releasing early must not leave `fired` true — only a full 900ms hold
    /// may fire. This is the mutant the brief calls out explicitly ("hold
    /// fires on releaseEarly — dies").
    func testHoldConfirmReleaseEarlyNeverFires() {
        var h = HoldConfirmModel(duration: 0.9)
        h.tick(elapsed: 0.5)
        h.releaseEarly()
        XCTAssertFalse(h.fired)
    }

    /// Once fired, further `tick`/`releaseEarly` calls are no-ops — a lingering
    /// gesture callback after completion can't reset or re-fire the control.
    func testHoldConfirmIsLatchedAfterFiring() {
        var h = HoldConfirmModel(duration: 0.9)
        h.tick(elapsed: 0.9)
        XCTAssertTrue(h.fired)

        h.releaseEarly()
        XCTAssertTrue(h.fired, "firing must latch")
        XCTAssertEqual(h.progress, 1, "a fired control does not reset its progress")
    }

    /// Progress must track proportionally before the threshold, not just
    /// jump straight from 0 to 1.
    func testHoldConfirmProgressIsProportional() {
        var h = HoldConfirmModel(duration: 0.9)
        h.tick(elapsed: 0.45)
        XCTAssertEqual(h.progress, 0.5, accuracy: 0.0001)
    }

    // MARK: - HoldConfirmModel — cancellation (view disappearance mid-hold)
    //
    // `HoldToConfirm` schedules its completion via `DispatchQueue.asyncAfter`,
    // which keeps running even if the hosting view disappears mid-hold (a
    // phase change dismissing the exit-chain cover this control lives on,
    // for instance) with no `.onEnded` ever firing to catch it the way a
    // normal release does. `invalidate()` is the model-level guarantee this
    // can't misfire: it bumps `generation` so a `tick` call that arrives
    // after invalidation — even from that already-scheduled completion — can
    // never fire the control. These tests drive that contract directly,
    // independent of the view's `.onDisappear` wiring.

    /// The exact scenario the fix addresses: a hold begins, is invalidated
    /// (simulating the hosting view disappearing before the gesture ends),
    /// and a `tick` call for the full duration — exactly what a stale
    /// scheduled completion would still deliver — must not fire it.
    func testHoldConfirmInvalidateCancelsInFlightHold() {
        var h = HoldConfirmModel(duration: 0.9)
        h.beginHold()
        h.invalidate()
        h.tick(elapsed: 0.9)
        XCTAssertFalse(h.fired, "an invalidated hold must never fire, even if ticked to completion")
        XCTAssertEqual(h.progress, 0)
    }

    /// A fresh press after a cancellation must work normally — `invalidate()`
    /// permanently disabling the model would be its own regression.
    func testHoldConfirmBeginHoldResumesAfterInvalidate() {
        var h = HoldConfirmModel(duration: 0.9)
        h.beginHold()
        h.invalidate()
        h.beginHold() // a new press, after the prior hold was cancelled
        h.tick(elapsed: 0.9)
        XCTAssertTrue(h.fired, "a new hold started after invalidation must still be able to fire")
    }

    /// `invalidate()` must not un-fire an already-completed hold — a late
    /// disappearance after the gesture already succeeded is a no-op.
    func testHoldConfirmInvalidateDoesNotUnfire() {
        var h = HoldConfirmModel(duration: 0.9)
        h.beginHold()
        h.tick(elapsed: 0.9)
        XCTAssertTrue(h.fired)

        h.invalidate()
        XCTAssertTrue(h.fired, "invalidate must not un-fire a completed hold")
        XCTAssertEqual(h.progress, 1)
    }

    // MARK: - DialModel — tick math (Task 4 brief, spec §4.4)
    //
    // `CountdownDial` (296×296, 60 ticks at 6° spacing) delegates all of its
    // tick-count/length/opacity/center-string math to `DialModel` so it's
    // pinned here without a view or the simulator's rendering pipeline.

    /// The brief's halfway case: 120 total minutes, 60 remaining → half the
    /// ring (30 of 60 ticks) reads as elapsed.
    func testDialModelElapsedTickCountHalfway() {
        let m = DialModel(total: 120, remaining: 60)
        XCTAssertEqual(m.elapsedTickCount, 30)
    }

    /// Zero remaining means the session is fully spent — all 60 ticks read
    /// as elapsed, not 59 (floor of exactly 1.0 * 60 must not underflow).
    func testDialModelElapsedTickCountAtZeroRemaining() {
        let m = DialModel(total: 120, remaining: 0)
        XCTAssertEqual(m.elapsedTickCount, 60)
    }

    /// A session that hasn't started yet (remaining == total) shows zero
    /// elapsed ticks.
    func testDialModelElapsedTickCountWhenRemainingEqualsTotal() {
        let m = DialModel(total: 90, remaining: 90)
        XCTAssertEqual(m.elapsedTickCount, 0)
    }

    /// `remaining` exceeding `total` (e.g. a deadline nudged later) must
    /// clamp to 0 elapsed rather than going negative.
    func testDialModelElapsedTickCountClampsWhenRemainingExceedsTotal() {
        let m = DialModel(total: 60, remaining: 90)
        XCTAssertEqual(m.elapsedTickCount, 0)
    }

    /// Every 5th tick (0, 5, ...) is the long 13px mark; the rest are 8px.
    /// This is the mutant the brief calls out: dropping the every-5th rule
    /// (all ticks 8px) must fail this test.
    func testDialModelTickLengths() {
        let m = DialModel(total: 120, remaining: 60)
        XCTAssertEqual(m.length(forTick: 0), 13)
        XCTAssertEqual(m.length(forTick: 5), 13)
        XCTAssertEqual(m.length(forTick: 59), 8)
    }

    /// Opacity splits exactly at the elapsed/remaining boundary: the tick
    /// just before `elapsedTickCount` reads elapsed (0.66); the tick at
    /// `elapsedTickCount` reads remaining (0.16).
    func testDialModelTickOpacitySplitsAroundElapsedBoundary() {
        let m = DialModel(total: 120, remaining: 60) // elapsedTickCount == 30
        XCTAssertEqual(m.opacity(forTick: 29), 0.66)
        XCTAssertEqual(m.opacity(forTick: 30), 0.16)
    }

    /// Center-string format is minute precision, "H:MM", no seconds — pinned
    /// against both a >1hr and a <1hr value (hours may be 0).
    func testDialModelCenterStringFormatsMinutePrecision() {
        XCTAssertEqual(DialModel.formatCenter(minutes: 72), "1:12")
        XCTAssertEqual(DialModel.formatCenter(minutes: 47), "0:47")
    }

    // MARK: - StakeSliderModel — sessionSetup's drag curve (Task 6 brief, spec §2 CL-9/§4.1)
    //
    // CL-9 locks the stake slider at $10 floor, $200 cap, exponent 2.2. These
    // tests drive `StakeSliderModel` directly — no view, no simulator — the
    // same posture as the gate models above.

    /// The floor: a fraction of 0 (or below) must read exactly $10, not a
    /// rounded-down curve value.
    func testStakeSliderModelFloorAtZeroFraction() {
        let m = StakeSliderModel(min: 10, max: 200, exponent: 2.2)
        XCTAssertEqual(m.value(forFraction: 0), 10)
    }

    /// The cap: a fraction of 1 (or above) must read exactly $200 — the
    /// mutant this pin exists to kill is the cap silently drifting to the
    /// prototype's stale $500 mock (brief Step 5).
    func testStakeSliderModelCapAtOneFraction() {
        let m = StakeSliderModel(min: 10, max: 200, exponent: 2.2)
        XCTAssertEqual(m.value(forFraction: 1), 200)
    }

    /// The exact exponential midpoint, pinned against the RAW (unrounded)
    /// curve so the pin is exact rather than "within a rounding error" — the
    /// mutant this exists to kill is the exponent silently drifting from 2.2
    /// to 1.0 (linear), per the brief's Step 5 mutation.
    func testStakeSliderModelMidpointMatchesExponentialCurve() {
        let m = StakeSliderModel(min: 10, max: 200, exponent: 2.2)
        let expected = 10 + 190 * pow(0.5, 2.2)
        XCTAssertEqual(m.rawValue(forFraction: 0.5), expected, accuracy: 0.01)
    }

    /// Strict monotonicity over 100 samples, driven against the RAW curve —
    /// not the whole-dollar-rounded `value(forFraction:)`, which genuinely
    /// collapses several adjacent fractions to the same dollar near the
    /// compressed low end of a $190 range (e.g. f=0.01...0.07 all round to
    /// $10): that collapse is the curve behaving correctly, not a bug, so
    /// pinning strict monotonicity on the rounded output would be pinning an
    /// artifact of dollar granularity rather than the curve itself.
    func testStakeSliderModelRawCurveIsStrictlyMonotonic() {
        let m = StakeSliderModel(min: 10, max: 200, exponent: 2.2)
        var previous = m.rawValue(forFraction: 0)
        for i in 1...100 {
            let fraction = Double(i) / 100
            let value = m.rawValue(forFraction: fraction)
            XCTAssertGreaterThan(value, previous, "curve must strictly increase at fraction \(fraction)")
            previous = value
        }
    }

    /// Fractions outside 0...1 clamp to the endpoints rather than
    /// extrapolating past them or producing NaN.
    func testStakeSliderModelClampsOutOfRangeFractions() {
        let m = StakeSliderModel(min: 10, max: 200, exponent: 2.2)
        XCTAssertEqual(m.value(forFraction: -0.5), 10)
        XCTAssertEqual(m.value(forFraction: 1.5), 200)
    }

    /// `fraction(forValue:)` is the inverse of `value(forFraction:)` at the
    /// endpoints, and clamps an out-of-range stored value into range rather
    /// than producing a NaN (a value below `min` would otherwise raise a
    /// negative base to a fractional power).
    func testStakeSliderModelFractionForValueRoundTripsAtEndpointsAndClamps() {
        let m = StakeSliderModel(min: 10, max: 200, exponent: 2.2)
        XCTAssertEqual(m.fraction(forValue: 10), 0)
        XCTAssertEqual(m.fraction(forValue: 200), 1)
        XCTAssertEqual(m.fraction(forValue: 5), 0, "below-floor values clamp to the floor fraction")
        XCTAssertEqual(m.fraction(forValue: 500), 1, "above-cap values clamp to the cap fraction")
    }

    /// The default initializer resolves to the exact CL-9 constants — pins
    /// the "injectable only so tests can exercise other values" default
    /// against silent drift. Asserted against LITERAL values (not
    /// `TitheAmountPolicy.floor`/`.cap` themselves) so a regression to the
    /// underlying policy constant — e.g. the brief's cap-drift mutant,
    /// $200 → $500 — actually fails this test instead of trivially agreeing
    /// with whatever the policy says.
    func testStakeSliderModelDefaultsMatchCL9() {
        let m = StakeSliderModel()
        XCTAssertEqual(m.min, 10)
        XCTAssertEqual(m.max, 200)
        XCTAssertEqual(m.exponent, 2.2)
    }

    // MARK: - SetupFlowModel — three-step container state (Task 7 brief, spec §5)
    //
    // `SetupFlowView` replaces the setup cover's content with a three-step
    // flow (setup → paths → review). `SetupFlowModel` is the pure,
    // `ObservableObject` step state backing it — driven directly here with no
    // view, same posture as every other gate model in this file. The table
    // is exactly the brief's own: setup→paths→review forward; review
    // goBack→paths→setup backward; setup's goBack is a no-op (the first step
    // carries no back affordance, spec §5's "quiet back chevron" wording).

    func testSetupFlowModelStartsAtSetup() {
        let flow = SetupFlowModel()
        XCTAssertEqual(flow.step, .setup)
    }

    func testSetupFlowModelAdvancesThroughAllThreeSteps() {
        let flow = SetupFlowModel()
        XCTAssertEqual(flow.step, .setup)
        flow.advance()
        XCTAssertEqual(flow.step, .paths)
        flow.advance()
        XCTAssertEqual(flow.step, .review)
    }

    /// Review is the last step — the brief's table lists only the forward
    /// chain through review; a further `advance()` must not walk off the end
    /// into a fourth, nonexistent step.
    func testSetupFlowModelAdvanceAtReviewIsANoOp() {
        let flow = SetupFlowModel()
        flow.advance()
        flow.advance()
        XCTAssertEqual(flow.step, .review)
        flow.advance()
        XCTAssertEqual(flow.step, .review, "review has no further forward step")
    }

    func testSetupFlowModelGoBackReturnsThroughPathsThenSetup() {
        let flow = SetupFlowModel()
        flow.advance()
        flow.advance()
        XCTAssertEqual(flow.step, .review)
        flow.goBack()
        XCTAssertEqual(flow.step, .paths)
        flow.goBack()
        XCTAssertEqual(flow.step, .setup)
    }

    /// Setup carries no back affordance (spec §5) — `goBack()` from the
    /// first step must be a no-op, not an underflow into some prior state.
    func testSetupFlowModelGoBackAtSetupIsANoOp() {
        let flow = SetupFlowModel()
        XCTAssertEqual(flow.step, .setup)
        flow.goBack()
        XCTAssertEqual(flow.step, .setup)
    }
}
