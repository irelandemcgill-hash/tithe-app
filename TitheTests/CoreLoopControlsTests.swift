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
}
