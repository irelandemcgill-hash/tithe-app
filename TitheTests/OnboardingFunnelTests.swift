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

    // MARK: - FD-124(g): the pre-sign-in funnel is not silent in Release

    /// A Release install that fails before sign-in must leave something under the app's own
    /// subsystem. Verified absent on the running build (release-flag-walk/MANIFEST.md:152-154).
    /// `.notice` and `.error` are the two levels the unified log persists by default; `.info` and
    /// `.debug` would not appear in a field `log show`, so neither is accepted here.
    /// *** NAMED MUTANT (log-level-info) — change either line to `.info`: dies on the level check. ***
    /// *** NAMED MUTANT (log-redacted) — drop `privacy: .public`: dies on the privacy check. ***
    func test_theLaunchConfigOutcomeAndEveryOnboardingBeatAreRecorded() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        XCTAssertTrue(code.contains("TitheLog.general.notice(\"launchConfig fetched:"),
                      "the one fetched value that changes what onboarding offers is not recorded")
        XCTAssertTrue(code.contains("TitheLog.general.notice(\"onboarding beat:"),
                      "no beat transition is recorded")
        XCTAssertFalse(code.contains("TitheLog.general.info(\"launchConfig"),
                       ".info does not persist to the unified log; a field diagnosis would not see it")
        let publicMarks = code.components(separatedBy: "privacy: .public").count - 1
        XCTAssertGreaterThanOrEqual(publicMarks, 2,
                                    "a diagnostic value without `privacy: .public` renders as <private> in Release")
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
//
// Controller ruling 4 (2026-08-29, post-review): the pre-sign-in beats
// (`.manifesto` through `.algorithmAudit`) are the exact funnel segment the
// plan cares about most (the audit-step stall risk), so silently dropping
// them because no Firebase uid exists yet defeats the task's purpose.
// `currentUserIDProvider` and `firestoreWriter` are the two seams that make
// the fix testable without a live Firebase session — both are mutable
// statics, so every test that touches them saves/restores the originals.
//
// Mutation-verified: letting `flushPendingIfNeeded` clear the buffer
// regardless of write outcome kills `testFailedFlushKeepsTheBufferForRetry`
// — observed, then reverted (see the task's report for the transcript).
//
// Task review finding (Important, post-Controller-ruling-4): the flush read
// the buffer synchronously but only cleared it in the async write's
// completion, so a member advancing beats faster than one round trip could
// trigger a second flush of the still-uncleared buffer — double-counting
// exactly the pre-auth segment the fix exists to protect.
// `isFlushInFlight` closes that window; every test resets it in
// setUp/tearDown since it is a mutable static.
//
// Mutation-verified: removing the `isFlushInFlight` guard kills
// `testOverlappingFlushDoesNotDoubleCountTheBuffer` — observed, then
// reverted (see the task's report for the transcript).

final class OnboardingFunnelTelemetryTests: XCTestCase {

    private var defaults: UserDefaults!
    private let suiteName = "OnboardingFunnelTelemetryTests"

    private var originalUserIDProvider: (() -> String?)!
    private var originalFirestoreWriter: ((String, [String: Any], @escaping (Bool) -> Void) -> Void)!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
        originalUserIDProvider = OnboardingFunnelTelemetry.currentUserIDProvider
        originalFirestoreWriter = OnboardingFunnelTelemetry.firestoreWriter
        OnboardingFunnelTelemetry.isFlushInFlight = false
    }

    override func tearDown() {
        OnboardingFunnelTelemetry.isFlushInFlight = false
        OnboardingFunnelTelemetry.currentUserIDProvider = originalUserIDProvider
        OnboardingFunnelTelemetry.firestoreWriter = originalFirestoreWriter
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

    // MARK: Pre-auth buffering (Controller ruling 4, 2026-08-29)

    func testPreAuthBeatBuffersInsteadOfDropping() {
        OnboardingFunnelTelemetry.currentUserIDProvider = { nil }
        var writerCalls = 0
        OnboardingFunnelTelemetry.firestoreWriter = { _, _, completion in
            writerCalls += 1
            completion(true)
        }

        OnboardingFunnelTelemetry.recordBeat(to: .thesis, dwell: nil, defaults: defaults)
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .thesis, defaults: defaults), 1)
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingDwellSeconds(for: .thesis, defaults: defaults), 0,
                       "no dwell was supplied for this beat — nothing should accumulate")

        OnboardingFunnelTelemetry.recordBeat(to: .thesis, dwell: 20, defaults: defaults)
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .thesis, defaults: defaults), 2,
                       "a second pre-auth visit must accumulate, not overwrite")
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingDwellSeconds(for: .thesis, defaults: defaults), 20)

        XCTAssertEqual(writerCalls, 0, "no Firestore write must be attempted before a member exists")
    }

    func testPostAuthWriteFlushesTheBufferAndClearsIt() {
        // Buffer two pre-auth beats.
        OnboardingFunnelTelemetry.currentUserIDProvider = { nil }
        OnboardingFunnelTelemetry.firestoreWriter = { _, _, completion in completion(true) }
        OnboardingFunnelTelemetry.recordBeat(to: .thesis, dwell: nil, defaults: defaults)
        OnboardingFunnelTelemetry.recordBeat(to: .problem, dwell: 12, defaults: defaults)

        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .thesis, defaults: defaults), 1, "sanity: buffered before sign-in")
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .problem, defaults: defaults), 1)
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingDwellSeconds(for: .problem, defaults: defaults), 12)

        // Sign in — the next beat write must flush the buffer.
        OnboardingFunnelTelemetry.currentUserIDProvider = { "uid-123" }
        var flushedFieldSets: [[String: Any]] = []
        OnboardingFunnelTelemetry.firestoreWriter = { _, fields, completion in
            flushedFieldSets.append(fields)
            completion(true)
        }

        OnboardingFunnelTelemetry.recordBeat(to: .signIn, dwell: 3, defaults: defaults)

        let flushWrite = flushedFieldSets.first { $0[OnboardingFunnelTelemetry.reachField(.thesis)] != nil }
        XCTAssertNotNil(flushWrite, "the buffered .thesis reach must be flushed once a uid exists")
        XCTAssertNotNil(flushWrite?[OnboardingFunnelTelemetry.reachField(.problem)])
        XCTAssertNotNil(flushWrite?[OnboardingFunnelTelemetry.dwellField(.problem)])

        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .thesis, defaults: defaults), 0, "a successful flush must clear the buffer")
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .problem, defaults: defaults), 0)
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingDwellSeconds(for: .problem, defaults: defaults), 0)
    }

    func testFailedFlushKeepsTheBufferForRetry() {
        OnboardingFunnelTelemetry.currentUserIDProvider = { nil }
        OnboardingFunnelTelemetry.firestoreWriter = { _, _, completion in completion(true) }
        OnboardingFunnelTelemetry.recordBeat(to: .tagline, dwell: 8, defaults: defaults)

        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .tagline, defaults: defaults), 1)

        // Sign in, but every Firestore write (flush included) is rejected.
        OnboardingFunnelTelemetry.currentUserIDProvider = { "uid-456" }
        OnboardingFunnelTelemetry.firestoreWriter = { _, _, completion in completion(false) }

        OnboardingFunnelTelemetry.recordBeat(to: .howItWorks, dwell: 4, defaults: defaults)

        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .tagline, defaults: defaults), 1,
                       "a failed flush must leave the buffer untouched so a later flush can retry")
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingDwellSeconds(for: .tagline, defaults: defaults), 8)
    }

    func testRecordCompleteIfNeededAlsoFlushesPendingBuffer() {
        OnboardingFunnelTelemetry.currentUserIDProvider = { nil }
        OnboardingFunnelTelemetry.firestoreWriter = { _, _, completion in completion(true) }
        OnboardingFunnelTelemetry.recordBeat(to: .manifesto, dwell: nil, defaults: defaults)
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .manifesto, defaults: defaults), 1)

        OnboardingFunnelTelemetry.currentUserIDProvider = { "uid-789" }
        var sawManifestoFlush = false
        OnboardingFunnelTelemetry.firestoreWriter = { _, fields, completion in
            if fields[OnboardingFunnelTelemetry.reachField(.manifesto)] != nil { sawManifestoFlush = true }
            completion(true)
        }

        OnboardingFunnelTelemetry.recordCompleteIfNeeded(defaults: defaults)

        XCTAssertTrue(sawManifestoFlush, "completion must also flush any still-pending pre-auth beats")
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .manifesto, defaults: defaults), 0)
    }

    /// Controller ruling 4 explicitly called for checking this rather than
    /// assuming it: `AppGroupPurge.everything()` sweeps by the literal
    /// `tithe.` prefix (a generic sweep, not a maintained key list — see
    /// `AppGroupPurgeTests`), so any key this enum owns must actually carry
    /// that prefix to be covered. `completeRecordedKey` did NOT before this
    /// fix (it was `"telemetry.onboarding.completeRecorded"`, matching
    /// `ConsequenceTelemetry.lastFiredKey`'s then-unprefixed shape — itself
    /// rekeyed under the prefix on 2026-08-29, see
    /// `ConsequenceTelemetryTests`' migration tests) — this test
    /// pins the corrected, purge-covered shape for both the marker and the
    /// new pending buffer.
    func testPendingBufferAndCompleteMarkerAreSweptByAppGroupPurge() {
        OnboardingFunnelTelemetry.currentUserIDProvider = { nil }
        OnboardingFunnelTelemetry.firestoreWriter = { _, _, completion in completion(true) }
        OnboardingFunnelTelemetry.recordBeat(to: .thesis, dwell: 5, defaults: defaults)
        OnboardingFunnelTelemetry.recordCompleteIfNeeded(defaults: defaults)

        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .thesis, defaults: defaults), 1, "sanity: buffered")
        XCTAssertTrue(defaults.bool(forKey: OnboardingFunnelTelemetry.completeRecordedKey), "sanity: marker set")

        AppGroupPurge.everything(in: defaults)

        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .thesis, defaults: defaults), 0,
                       "the pending buffer must not survive account deletion")
        XCTAssertFalse(defaults.bool(forKey: OnboardingFunnelTelemetry.completeRecordedKey),
                        "the completion marker must not survive account deletion")
    }

    /// Task review finding (Important): `flushPendingIfNeeded` read the
    /// buffer synchronously but cleared it only inside the async write's
    /// completion. A member advancing beats faster than one round trip
    /// (slow network, offline-persistence queuing) would re-read the
    /// still-uncleared buffer on the SECOND `recordBeat` and issue a
    /// duplicate flush write before the first one's completion ever fired
    /// — silently double-counting the pre-auth segment. This simulates
    /// that overlap by capturing (never invoking) the first flush's
    /// completion, mimicking an in-flight write.
    func testOverlappingFlushDoesNotDoubleCountTheBuffer() {
        // Buffer two pre-auth beats.
        OnboardingFunnelTelemetry.currentUserIDProvider = { nil }
        OnboardingFunnelTelemetry.firestoreWriter = { _, _, completion in completion(true) }
        OnboardingFunnelTelemetry.recordBeat(to: .thesis, dwell: nil, defaults: defaults)
        OnboardingFunnelTelemetry.recordBeat(to: .problem, dwell: 10, defaults: defaults)

        // Sign in. Capture every write's fields, but hold every completion
        // open — nothing has "returned from the network" yet.
        OnboardingFunnelTelemetry.currentUserIDProvider = { "uid-slow" }
        var capturedFieldSets: [[String: Any]] = []
        var heldCompletions: [(Bool) -> Void] = []
        OnboardingFunnelTelemetry.firestoreWriter = { _, fields, completion in
            capturedFieldSets.append(fields)
            heldCompletions.append(completion)
            // Deliberately not invoked — simulates a write still in flight.
        }

        // First post-auth beat: triggers the flush (now in flight) plus its
        // own beat write.
        OnboardingFunnelTelemetry.recordBeat(to: .signIn, dwell: 2, defaults: defaults)
        // A second beat arrives before the flush's round trip completes.
        OnboardingFunnelTelemetry.recordBeat(to: .familyControls, dwell: 4, defaults: defaults)

        let flushWritesContainingThesis = capturedFieldSets.filter {
            $0[OnboardingFunnelTelemetry.reachField(.thesis)] != nil
        }
        XCTAssertEqual(flushWritesContainingThesis.count, 1,
                       "a second recordBeat before the first flush's write completes must not re-flush the still-uncleared buffer")

        // Now let every held-open write actually complete (the flush write
        // and the two per-beat writes) — order doesn't matter for what's
        // being asserted below.
        heldCompletions.forEach { $0(true) }

        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .thesis, defaults: defaults), 0,
                       "the buffer must end up cleared exactly once, after the single flush succeeds")
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingReachCount(for: .problem, defaults: defaults), 0)
        XCTAssertEqual(OnboardingFunnelTelemetry.pendingDwellSeconds(for: .problem, defaults: defaults), 0)
    }
}
