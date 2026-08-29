import XCTest
@testable import Tithe

// MARK: - OnboardingFunnelTests
//
// Task 4 (2026-08-29 failure-states-and-funnel plan): the SDK-free observer
// seam on `OnboardingState` — `onScreenTransition: ((OnboardingScreen,
// OnboardingScreen, TitheMethod?) -> Void)?` — that a later task wires to
// funnel telemetry. Purely additive: nil by default, zero behavior change
// when nil (pinned explicitly below), and fired ONLY by the three sites in
// `OnboardingState.swift` that assign `currentScreen` as part of a genuine
// navigation transition — `advance()`, `goBack()`, and the defensive
// forward-skip hop `skipAlgorithmAudit()`. State-restoration sites (init,
// `reset()`, the DEBUG start-screen override) never fire and are untouched
// by this task.
//
// Mutation-verified: firing on the .manifesto goBack() no-op (removing the
// "did the screen actually change" guard before the fire) kills
// `testManifestoGoBackFiresNothing` — observed, then reverted (see the
// task's report for the transcript).

final class OnboardingFunnelTests: XCTestCase {

    // MARK: Full spine walk

    /// The full D15 spine (cold open through celebration, .future path),
    /// walked with `advance()` and a recorder closure. Pins that exactly one
    /// ordered (from, to, method) tuple fires per beat — no dupes, no
    /// drops — and that `method` is nil for every beat up to and including
    /// arrival at `.redirect`, then non-nil for every beat after, matching
    /// how the redirect screen sets `selectedMethod` before calling
    /// `advance()` in production.
    func testFullSpineWalkFiresOneOrderedTuplePerBeatMethodNonNilAfterFork() {
        let state = OnboardingState()
        state.currentScreen = .manifesto
        // A prior test's persisted App Group write can otherwise leak a stale
        // selectedMethod into this fresh OnboardingState() — pin the
        // pre-fork state explicitly rather than relying on test order.
        state.selectedMethod = nil

        var recorded: [(OnboardingScreen, OnboardingScreen, TitheMethod?)] = []
        state.onScreenTransition = { from, to, method in
            recorded.append((from, to, method))
        }

        let spine: [OnboardingScreen] = [
            .manifesto, .thesis, .problem, .tagline, .howItWorks, .redirect,
            .pathConcrete, .theDeal, .algorithmAudit, .signIn,
            .familyControls, .appSelection, .amount, .linkAccounts,
            .paywall, .startingSchedule, .celebration,
        ]
        let forkIndex = spine.firstIndex(of: .redirect)!

        for target in spine.dropFirst() {
            if state.currentScreen == .redirect {
                // Mirrors production: the redirect screen sets
                // selectedMethod, THEN calls advance() — the fire helper
                // must read it live, not a value captured earlier.
                state.selectedMethod = .future
            }
            state.advance()
            XCTAssertEqual(state.currentScreen, target,
                            "the spine must match the D14/D15 board order — fix the test's spine, not the routing table")
        }

        XCTAssertEqual(recorded.count, spine.count - 1,
                        "exactly one fired tuple per beat — no dupes, no drops")

        for (index, (firedFrom, firedTo, method)) in recorded.enumerated() {
            let expectedFrom = spine[index]
            let expectedTo = spine[index + 1]
            XCTAssertEqual(firedFrom, expectedFrom, "beat \(index): wrong `from`")
            XCTAssertEqual(firedTo, expectedTo, "beat \(index): wrong `to`")

            let toIndex = index + 1
            if toIndex <= forkIndex {
                XCTAssertNil(method, "\(expectedFrom) -> \(expectedTo): method must be nil before the fork resolves")
            } else {
                XCTAssertEqual(method, .future, "\(expectedFrom) -> \(expectedTo): method must be captured live after the fork")
            }
        }
    }

    // MARK: goBack — reversed pair

    /// goBack() fires the exact reversed pair of the forward advance() that
    /// produced the position, when the screen actually changes.
    func testGoBackFiresTheExactReversedPairOfTheForwardAdvance() {
        let state = OnboardingState()
        state.currentScreen = .theDeal

        var recorded: [(OnboardingScreen, OnboardingScreen, TitheMethod?)] = []
        state.onScreenTransition = { from, to, method in recorded.append((from, to, method)) }

        state.advance()
        XCTAssertEqual(state.currentScreen, .algorithmAudit)

        state.goBack()
        XCTAssertEqual(state.currentScreen, .theDeal)

        XCTAssertEqual(recorded.count, 2, "one fired tuple for the advance, one for the goBack")
        XCTAssertEqual(recorded[0].0, .theDeal)
        XCTAssertEqual(recorded[0].1, .algorithmAudit)
        XCTAssertEqual(recorded[1].0, .algorithmAudit)
        XCTAssertEqual(recorded[1].1, .theDeal, "goBack must fire the reversed pair of the advance that produced the position")
    }

    // MARK: manifesto goBack — the pinned no-op

    /// The manifesto is a one-way cold open (D15): goBack() there is a
    /// no-op per the existing routing pin, and MUST NOT fire the observer.
    /// This is the mutant target: fire unconditionally on goBack() (drop
    /// the "did currentScreen actually change" guard) and this test dies.
    func testManifestoGoBackFiresNothing() {
        let state = OnboardingState()
        state.currentScreen = .manifesto

        var firedCount = 0
        state.onScreenTransition = { _, _, _ in firedCount += 1 }

        state.goBack()

        XCTAssertEqual(state.currentScreen, .manifesto, "the cold open's Back is a no-op")
        XCTAssertEqual(firedCount, 0, "a no-op call must never fire the observer")
    }

    // MARK: defensive forward-skip hop

    /// skipAlgorithmAudit() — the defensive forward-skip hop named in the
    /// brief — fires exactly one call for its one hop.
    func testSkipAlgorithmAuditFiresOneHop() {
        let state = OnboardingState()
        state.currentScreen = .algorithmAudit

        var recorded: [(OnboardingScreen, OnboardingScreen, TitheMethod?)] = []
        state.onScreenTransition = { from, to, method in recorded.append((from, to, method)) }

        state.skipAlgorithmAudit()

        XCTAssertEqual(state.currentScreen, .signIn)
        XCTAssertEqual(recorded.count, 1, "one call per hop")
        XCTAssertEqual(recorded[0].0, .algorithmAudit)
        XCTAssertEqual(recorded[0].1, .signIn)
    }

    // MARK: nil observer — explicit no-behavior-change pin

    /// The seam is nil by default, and every navigation method must behave
    /// identically whether or not an observer is attached — this is the
    /// explicit pin the brief calls for, beyond the pre-existing ~1114-test
    /// suite that exercises these paths with no observer at all.
    func testNilObserverChangesNoBehavior() {
        let state = OnboardingState()
        XCTAssertNil(state.onScreenTransition, "nil by default")

        state.currentScreen = .theDeal
        state.advance()
        XCTAssertEqual(state.currentScreen, .algorithmAudit, "advance() must behave identically with no observer set")

        state.goBack()
        XCTAssertEqual(state.currentScreen, .theDeal, "goBack() must behave identically with no observer set")

        state.currentScreen = .algorithmAudit
        state.skipAlgorithmAudit()
        XCTAssertEqual(state.currentScreen, .signIn, "skipAlgorithmAudit() must behave identically with no observer set")

        state.currentScreen = .manifesto
        state.goBack()
        XCTAssertEqual(state.currentScreen, .manifesto, "the manifesto no-op must remain a no-op with no observer set")
    }
}

// MARK: - OnboardingFunnelTelemetryTests
//
// Task 5 (2026-08-29 failure-states-and-funnel plan): the telemetry that
// consumes Task 4's `onScreenTransition` seam. Extends
// `ConsequenceTelemetry`'s shipped pattern (flat best-effort counter
// fields on the member's own Firestore user doc, no PII) into the
// onboarding funnel — per-beat reach + dwell, and a one-time completion
// counter.
//
// Mutation-verified: removing the 1800s cap in `dwellSeconds` kills
// `testDwellSecondsCapsAtEighteenHundred` — observed, then reverted (see
// the task's report for the transcript).

final class OnboardingFunnelTelemetryTests: XCTestCase {

    private var defaults: UserDefaults!
    private let suiteName = "OnboardingFunnelTelemetryTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    // MARK: Dwell — pure function

    func testDwellSecondsNormalGap() {
        let start = Date(timeIntervalSince1970: 1_000_000)
        let result = OnboardingFunnelTelemetry.dwellSeconds(now: start.addingTimeInterval(42), previous: start)
        XCTAssertEqual(result, 42)
    }

    func testDwellSecondsFirstBeatOfALaunchIsNil() {
        // No previous transition timestamp exists yet — the first beat of a
        // launch must not synthesize a fake dwell value.
        let result = OnboardingFunnelTelemetry.dwellSeconds(now: Date(), previous: nil)
        XCTAssertNil(result)
    }

    func testDwellSecondsCapsAtEighteenHundred() {
        // A background/foreground gap of one hour must be coarsened to the
        // 1800s cap, not reported verbatim — an outlier dwell (app left
        // open overnight, backgrounded mid-onboarding) must never swamp a
        // dashboard average of otherwise-real values.
        let start = Date(timeIntervalSince1970: 1_000_000)
        let result = OnboardingFunnelTelemetry.dwellSeconds(now: start.addingTimeInterval(3_600), previous: start)
        XCTAssertEqual(result, 1_800)
    }

    func testDwellSecondsAtExactlyTheCapIsUncapped() {
        let start = Date(timeIntervalSince1970: 1_000_000)
        let result = OnboardingFunnelTelemetry.dwellSeconds(now: start.addingTimeInterval(1_800), previous: start)
        XCTAssertEqual(result, 1_800)
    }

    func testDwellSecondsJustUnderTheCapIsExact() {
        let start = Date(timeIntervalSince1970: 1_000_000)
        let result = OnboardingFunnelTelemetry.dwellSeconds(now: start.addingTimeInterval(1_799), previous: start)
        XCTAssertEqual(result, 1_799)
    }

    func testDwellSecondsNonPositiveGapReturnsZeroNotNegative() {
        // Defensive: a clock-skew or reordered call must never produce a
        // negative dwell, which would DECREMENT the Firestore counter via
        // FieldValue.increment.
        let start = Date(timeIntervalSince1970: 1_000_000)
        let result = OnboardingFunnelTelemetry.dwellSeconds(now: start, previous: start.addingTimeInterval(10))
        XCTAssertEqual(result, 0)
    }

    // MARK: Dwell — stateful Clock wrapper

    func testClockFirstCallHasNoDwellThenTracksSubsequentGap() {
        let clock = OnboardingFunnelTelemetry.Clock()
        let t0 = Date(timeIntervalSince1970: 2_000_000)
        let t1 = t0.addingTimeInterval(30)

        XCTAssertNil(clock.dwellSeconds(now: t0), "first beat observed by a fresh clock has no prior transition")
        XCTAssertEqual(clock.dwellSeconds(now: t1), 30, "the clock must remember the PREVIOUS call's timestamp, not the first")
    }

    // MARK: Field-name shape — lowercase, no spaces, stable per-beat

    func testReachFieldCanonicalNamesForRepresentativeBeats() {
        // Pinned canonical forms, including the multi-word cases: the case
        // name lowercased directly, no separator inserted at camelCase
        // boundaries.
        XCTAssertEqual(OnboardingFunnelTelemetry.reachField(.thesis), "telemetry_onboarding_thesis")
        XCTAssertEqual(OnboardingFunnelTelemetry.reachField(.howItWorks), "telemetry_onboarding_howitworks")
        XCTAssertEqual(OnboardingFunnelTelemetry.reachField(.familyControls), "telemetry_onboarding_familycontrols")
        XCTAssertEqual(OnboardingFunnelTelemetry.reachField(.kycCollection), "telemetry_onboarding_kyccollection")
        XCTAssertEqual(OnboardingFunnelTelemetry.reachField(.charityPicker), "telemetry_onboarding_charitypicker")
    }

    func testDwellFieldAppendsDwellSSuffixToTheReachField() {
        XCTAssertEqual(OnboardingFunnelTelemetry.dwellField(.howItWorks), "telemetry_onboarding_howitworks_dwell_s")
        XCTAssertEqual(
            OnboardingFunnelTelemetry.dwellField(.howItWorks),
            OnboardingFunnelTelemetry.reachField(.howItWorks) + "_dwell_s"
        )
    }

    func testCompleteFieldConstant() {
        XCTAssertEqual(OnboardingFunnelTelemetry.completeField, "telemetry_onboarding_complete")
    }

    func testEveryScreenProducesLowercaseFieldsWithNoSpacesOrDots() {
        for screen in OnboardingScreen.allCases {
            let reach = OnboardingFunnelTelemetry.reachField(screen)
            let dwell = OnboardingFunnelTelemetry.dwellField(screen)
            for field in [reach, dwell] {
                XCTAssertEqual(field, field.lowercased(), "\(field) is not fully lowercase")
                XCTAssertFalse(field.contains(" "), "\(field) leaked a space")
                XCTAssertFalse(field.contains("."), "flat field must not be dotted: \(field)")
                XCTAssertTrue(field.hasPrefix("telemetry_onboarding_"), "\(field) lost the shared prefix")
            }
        }
    }

    func testBeatKeyIsStableAcrossRepeatedCalls() {
        XCTAssertEqual(OnboardingFunnelTelemetry.beatKey(.redirect), OnboardingFunnelTelemetry.beatKey(.redirect))
    }

    // MARK: Complete — fires exactly once (marker dedup)

    func testRecordCompleteIfNeededFiresExactlyOnce() {
        XCTAssertNil(defaults.object(forKey: OnboardingFunnelTelemetry.completeRecordedKey), "no marker before the first call")

        let firstCallRecorded = OnboardingFunnelTelemetry.recordCompleteIfNeeded(defaults: defaults)
        XCTAssertTrue(firstCallRecorded, "the first completion in this member's lifetime must record")
        XCTAssertTrue(defaults.bool(forKey: OnboardingFunnelTelemetry.completeRecordedKey), "marker must be set after recording")

        let secondCallRecorded = OnboardingFunnelTelemetry.recordCompleteIfNeeded(defaults: defaults)
        XCTAssertFalse(secondCallRecorded, "a second completion (re-onboarding without a fresh member) must be a no-op")

        let thirdCallRecorded = OnboardingFunnelTelemetry.recordCompleteIfNeeded(defaults: defaults)
        XCTAssertFalse(thirdCallRecorded, "dedup must hold across more than two calls")
    }

    func testRecordCompleteIfNeededMarkerIsPerDefaultsInstance() {
        // A fresh member (or a fresh App Group after account deletion, which
        // purges every key including this marker) must be able to record
        // again — the dedup is scoped to the marker, not to the process.
        let otherSuiteName = "OnboardingFunnelTelemetryTests.other"
        let otherDefaults = UserDefaults(suiteName: otherSuiteName)!
        otherDefaults.removePersistentDomain(forName: otherSuiteName)
        defer { otherDefaults.removePersistentDomain(forName: otherSuiteName) }

        XCTAssertTrue(OnboardingFunnelTelemetry.recordCompleteIfNeeded(defaults: defaults))
        XCTAssertTrue(OnboardingFunnelTelemetry.recordCompleteIfNeeded(defaults: otherDefaults),
                       "a distinct defaults instance (fresh member) must not be blocked by another member's marker")
    }
}
