import XCTest
@testable import Tithe

// MARK: - SplashViewTests
//
// The splash's two pure decisions (SplashView.swift), pinned away from the
// view: the 800ms indicator rule (D2/C7 — "fast launch shows nothing") and
// the boot handoff. Both are behavioral spec from the founder's flow board
// ("Tithe Splash.dc.html"), not decoration, which is why they live in pure
// functions the suite can table rather than in view timing nobody can assert.
//
// Mutation-verified (each mutant applied, observed killing the named test,
// reverted by inverse edit — see the lane's report):
//   M1 drop the 800ms gate (show = fraction < 1)     -> the fast-launch test
//   M2 fill duration 2.6s -> 26s                     -> the ramp tests
//   M3 drop the clamp                                 -> the full-track test
//   M4 reveal boundary > -> >=                        -> the fast-launch test
//   M5 handoff ignores the auth restore (always true) -> the returning-member test
//   M6 handoff drops the ephemeral-store short-circuit -> the synchronous-gates test
//   M7 handoff drops the watchdog term (return authRestored) -> the watchdog test
final class SplashViewTests: XCTestCase {

    // MARK: The 800ms rule

    /// D2's core promise: a launch that resolves quickly shows NO indicator —
    /// not a brief one, none. The comp gates on strictly-greater-than 800ms,
    /// so exactly 800ms is still a fast launch; that boundary is pinned here
    /// on purpose.
    func testAFastLaunchNeverShowsTheIndicator() {
        for elapsed: TimeInterval in [0, 0.12, 0.3, 0.799, 0.8] {
            let verdict = SplashIndicatorRule.evaluate(elapsed: elapsed)
            XCTAssertFalse(
                verdict.showIndicator,
                "A launch at \(elapsed)s is fast — the indicator must not exist yet"
            )
        }
    }

    /// Once boot has outlived the delay the indicator is there, and its fill
    /// is measured from the moment of REVEAL, not from boot — the comp's
    /// pct = (elapsed - 800) / 2600.
    func testTheIndicatorAppearsOnceBootHasOutlivedTheDelay() {
        let verdict = SplashIndicatorRule.evaluate(elapsed: 0.81)
        XCTAssertTrue(verdict.showIndicator)
        XCTAssertEqual(verdict.progress, (0.81 - 0.8) / 2.6, accuracy: 0.0001)
    }

    /// The comp's 2.6s ramp, sampled at a quarter and at half.
    func testTheFillTracksTheCompsRamp() {
        XCTAssertEqual(
            SplashIndicatorRule.evaluate(elapsed: 0.8 + 0.65).progress,
            0.25, accuracy: 0.0001
        )
        XCTAssertEqual(
            SplashIndicatorRule.evaluate(elapsed: 0.8 + 1.3).progress,
            0.5, accuracy: 0.0001
        )
    }

    /// A full track leaves rather than lingering (comp: pct < 100 is part of
    /// showProgress), and progress clamps at 1 no matter how long boot takes —
    /// a caller reading it late must never see 3.5 bars of fill.
    func testTheIndicatorLeavesOnceTheTrackIsFull() {
        let justFull = SplashIndicatorRule.evaluate(elapsed: 0.8 + 2.6)
        XCTAssertFalse(justFull.showIndicator)
        XCTAssertEqual(justFull.progress, 1.0)

        let veryLate = SplashIndicatorRule.evaluate(elapsed: 10)
        XCTAssertFalse(veryLate.showIndicator)
        XCTAssertEqual(veryLate.progress, 1.0)
    }

    // MARK: The handoff

    /// The one genuinely async gate: past onboarding, `currentUser == nil`
    /// means either "Keychain restore hasn't answered" or "signed out", and
    /// the splash must hold until the restore ANSWERS or every signed-in cold
    /// launch flashes the sign-in screen before landing on the tabs.
    func testTheSplashHoldsForAReturningMemberUntilAuthRestores() {
        XCTAssertFalse(
            SplashHandoff.isReady(
                storeIsEphemeral: false, onboardingComplete: true,
                authRestored: false, authWaitExpired: false
            ),
            "Onboarding is behind this member — the root decision needs the auth answer"
        )
        XCTAssertTrue(
            SplashHandoff.isReady(
                storeIsEphemeral: false, onboardingComplete: true,
                authRestored: true, authWaitExpired: false
            )
        )
    }

    /// The watchdog. The returning-member hold above is the app's only
    /// fail-CLOSED gate (house precedent: Gate 3's entitlement wait fails
    /// open), so it is bounded: once the ceiling expires the gate releases
    /// even with no auth answer, landing on Gate 2's sign-in — what a
    /// genuinely signed-out member gets — instead of a splash that never
    /// leaves.
    func testTheWatchdogBoundsTheFailClosedAuthHold() {
        XCTAssertTrue(
            SplashHandoff.isReady(
                storeIsEphemeral: false, onboardingComplete: true,
                authRestored: false, authWaitExpired: true
            ),
            "The auth restore never answered and the ceiling has passed — holding longer is the fail-closed hang the watchdog exists to forbid"
        )
        // The ceiling itself is contract, pinned literally so changes are
        // deliberate: it must be >= revealDelay + fillDuration (0.8 + 2.6)
        // so the indicator can COMPLETE its fill as the comp designs before
        // the watchdog fires — at anything lower the leave-when-full branch
        // is production-unreachable. And it must not quietly grow into an
        // effectively unbounded hold.
        XCTAssertEqual(
            SplashHandoff.authRestoreCeiling, 3.4, accuracy: 0.000000001,
            "The ceiling must be >= revealDelay + fillDuration (3.4s) so the fill completes before the watchdog releases the gate"
        )
    }

    /// Gate 0 (.ephemeral store) and Gate 1 (onboarding incomplete) are both
    /// decided synchronously at init, so neither waits on the auth restore —
    /// these are the fast launches where D2 says the member sees nothing.
    func testSynchronousGatesNeverWaitOnTheAuthRestore() {
        XCTAssertTrue(
            SplashHandoff.isReady(
                storeIsEphemeral: true, onboardingComplete: true,
                authRestored: false, authWaitExpired: false
            ),
            "An ephemeral store blocks the app regardless of auth — show it now"
        )
        XCTAssertTrue(
            SplashHandoff.isReady(
                storeIsEphemeral: true, onboardingComplete: false,
                authRestored: false, authWaitExpired: false
            )
        )
        XCTAssertTrue(
            SplashHandoff.isReady(
                storeIsEphemeral: false, onboardingComplete: false,
                authRestored: false, authWaitExpired: false
            ),
            "A fresh install goes straight to onboarding — nothing async gates it"
        )
    }
}
