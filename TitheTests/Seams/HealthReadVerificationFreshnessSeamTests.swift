import XCTest
@testable import Tithe

/// SEAM: "is the verdict about HealthKit read access still TRUE?" →
/// `HealthKitServiceProtocol.reverifyReadAccess()` →
/// `AppGroup.Keys.healthReadsVerified` → `SessionService.chooseFitnessEarnBack`.
///
/// THE WALK THAT FOUND IT (founder's device, Release build, Leg 2, 2026-08-09).
/// Health access had been DENIED at onboarding and GRANTED later in iOS Settings, on
/// the same install. The member broke a fitness session, chose "Move to unlock now",
/// and the session simply ended — no lock, no goal, no explanation. The carry preview
/// on the same screen read 7,500/day against a 15,000 target, which is the arithmetic
/// of a current of exactly 0 at half past two in the afternoon.
///
/// Nothing downstream was wrong. `healthReadsVerified` was written only by
/// `HealthKitService.applyReadVerification(_:)`, called only from
/// `requestAuthorization()`, called only from `Screen10_HealthKitPriming`. Nothing
/// re-probed, ever — so the verdict written the moment the member tapped "Don't Allow"
/// was the verdict for the life of the install. `chooseFitnessEarnBack`'s P0-4 guard
/// then refused to lock (correctly, against a stale fact), the §4.2 decision refresh
/// declined to write (correctly, against the same stale fact), and the member was
/// silently locked out of the whole fitness path.
///
/// THE LAW BEING EXTENDED. Spec §4.2 established that FIGURES are refreshed at the
/// decision moment, fail-safe direction preserved, one write point. This file is the
/// same law applied to the VERDICT: when the stored verdict is not `true`, the
/// decision-entry refresh re-probes before it decides anything, and the service — not
/// `SessionService` — writes what it finds.
///
/// WHY THE ASSERTIONS GO THROUGH `AppGroup.defaults`. `chooseFitnessEarnBack` holds no
/// reference to any health service; it reads that key and nothing else. A test that
/// asked the mock what it now believed would pass while the seam that actually gates
/// the lock stayed broken.
///
/// WHAT THIS FILE DOES NOT COVER, plainly:
///
///   • It does not prove `HealthKitService.reverifyReadAccess()` reaches HealthKit.
///     Its device half lives behind `#if DEBUG` in a binary no test can execute — the
///     same structural limit `HealthAuthorizationSeamTests` documents at length. What
///     is proven here is that `SessionService` asks at the right moment, honours the
///     answer, and never fabricates one.
///   • It does not prove a member who grants access in iOS Settings mid-session sees
///     anything change on screen before they tap. Nothing observes Settings; the probe
///     happens on the NEXT entry to the decision.
///   • It does not force the tap-before-probe interleaving. `chooseFitnessEarnBack` is
///     synchronous and the refresh is a fire-and-forget `Task`, so a fast tap decides
///     on the OLD verdict and clears out. That direction is safe and is asserted only
///     by reading the code, exactly as `FitnessProgressFreshnessSeamTests` says of its
///     own half of the same race.
@MainActor
final class HealthReadVerificationFreshnessSeamTests: XCTestCase {

    private var store: MockSessionStore!
    private var notifications: MockNotificationService!
    private var shields: MockShieldEnforcement!
    private var health: MockHealthKitService!
    private var service: SessionService!

    override func setUp() {
        super.setUp()
        clearKeys()
        ConsequenceStore().clear()
        store = MockSessionStore()
        notifications = MockNotificationService()
        shields = MockShieldEnforcement()
        health = MockHealthKitService()
        service = SessionService(store: store,
                                 notificationService: notifications,
                                 shieldService: shields)
    }

    override func tearDown() {
        clearKeys()
        ConsequenceStore().clear()
        service = nil
        health = nil
        store = nil
        notifications = nil
        shields = nil
        super.tearDown()
    }

    /// These paths read the REAL App Group, so every key touched has to be purged
    /// around each test or a neighbouring suite decides the outcome. Same list as
    /// `FitnessProgressFreshnessSeamTests` — deliberately, since these tests drive the
    /// same production sequence with one fact changed.
    private func clearKeys() {
        for key in [
            AppGroup.Keys.fitnessGoalTarget,
            AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalType,
            AppGroup.Keys.fitnessGoalSecondaryTarget,
            AppGroup.Keys.fitnessGoalSecondaryCurrent,
            AppGroup.Keys.fitnessGoalSecondaryType,
            AppGroup.Keys.fitnessPrimaryType,
            AppGroup.Keys.stepsBenchmark,
            AppGroup.Keys.workoutsBenchmark,
            AppGroup.Keys.activeMinutesEnabled,
            AppGroup.Keys.activeMinutesBenchmark,
            AppGroup.Keys.activeFitnessDebt,
            AppGroup.Keys.selectedMethod,
            AppGroup.Keys.healthReadsVerified,
            AppGroup.Keys.consequenceTriggeredSessionId,
            AppGroup.Keys.sessionScheduledEnd,
            AppGroup.Keys.sessionStartedAt,
            AppGroup.Keys.sessionActiveTargetSeconds,
            AppGroup.Keys.sessionIsActive,
            AppGroup.Keys.earlyExitRequested,
            // Proposal 2026-09-20-fitness-settle-survives-a-kill: several tests below
            // call confirmEarlyExit() and end the test AT `.fitnessExitDecision`
            // (testing the decision-time re-probe itself, not a further exit), which
            // now leaves this flag `true` in the real, shared App Group suite without
            // this line — see the identical note in FitnessProgressFreshnessSeamTests.
            AppGroup.Keys.fitnessExitDecisionInFlight,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    // MARK: - Fixtures

    /// Starts a wellbeing session on a step goal, with the stored read verdict placed
    /// in one of its three states.
    ///
    /// `storedVerdict: nil` leaves the key ABSENT, which is a distinct state from
    /// `false` and is the one a member reaches when `requestAuthorization()` THREW —
    /// Health restricted by Screen Time or MDM. Its catch branch writes no key at all.
    ///
    /// The seed is written by the REAL path (`persistFitnessGoalForSessionStart`),
    /// which reads the mock's `stepsToday` and does not consult the verdict. Passing
    /// `stepsAtStart: 0` reproduces the founder's screenshot: a service that looks
    /// unauthorized reports 0, and a 15,000 target carries at 7,500/day.
    private func startStepsSession(
        target: Int,
        stepsAtStart: Double,
        storedVerdict: Bool?
    ) {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
        AppGroup.defaults.set(target, forKey: AppGroup.Keys.stepsBenchmark)
        if let storedVerdict {
            AppGroup.defaults.set(storedVerdict, forKey: AppGroup.Keys.healthReadsVerified)
        }

        health.stepsToday = stepsAtStart
        service.healthKitService = health

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget), Double(target),
                       "precondition: the session-start seed must have written the goal these tests are about")
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent), stepsAtStart,
                       "precondition: the seed writes what the member had done AT START — the stale figure every assertion below is measured against")
        XCTAssertEqual(storedVerdictInAppGroup(), storedVerdict,
                       "precondition: the stored verdict is the single fact each of these tests varies")
    }

    /// Breaks the session and waits for the one refresh the decision gets. Production
    /// never awaits this; tests do, so "after entering the decision" is a defined
    /// moment rather than a sleep.
    private func breakSessionAndAwaitRefresh() async {
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision,
                       "precondition: these tests only mean anything from the fitness exit decision screen")
        await service.fitnessProgressRefreshTask?.value
    }

    private func storedVerdictInAppGroup() -> Bool? {
        AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool
    }

    private func currentInAppGroup() -> Double {
        AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
    }

    // MARK: - 1. The founder's walk, as a test

    /// THE ONE THAT WOULD HAVE CAUGHT IT. Denied at onboarding, granted later in iOS
    /// Settings, breaking a session that afternoon.
    ///
    /// Every number here is the walk's: a 15,000-step goal, a seed of 0 (the service
    /// looked unauthorized when the session began, so it reported nothing), and a
    /// member who has in fact walked 9,000 steps by the time they break. The carry
    /// preview the founder photographed — 7,500/day — is (15,000 − 0) ÷ 2, which is the
    /// arithmetic that gives the stale current away.
    ///
    /// The assertion that matters is the last one. `.fitnessConsequenceActive` with
    /// shields reapplied IS "Move to unlock now" doing what it says; `.earlyExit` is
    /// what the founder got, and it is what this whole file exists to make impossible.
    func testAMemberWhoGrantedHealthAfterDenyingItGetsTheLockTheyChose() async {
        startStepsSession(target: 15_000, stepsAtStart: 0, storedVerdict: false)

        // Health was granted in iOS Settings some time after onboarding. Nothing in the
        // app observed that; the member has simply been walking.
        health.probeVerdict = true
        health.stepsToday = 9_000

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(storedVerdictInAppGroup(), true,
                       "the stale false must be replaced by what a probe actually found — leaving it means every guard downstream keeps refusing this member forever, which is the bug: the verdict was written once at onboarding and nothing ever asked again")
        XCTAssertEqual(currentInAppGroup(), 9_000, accuracy: 0.001,
                       "and the re-verification must un-deaden the figures too: a current of 0 here is the founder's screenshot, where a 15,000 goal previewed a 7,500/day carry at half past two in the afternoon")

        service.chooseFitnessEarnBack()

        guard case .fitnessConsequenceActive = service.phase else {
            XCTFail("a member 6,000 steps short who chose 'Move to unlock now' must enter the earn-back window. .earlyExit here is exactly what the founder saw on the walk — the session just ended, with no lock, no goal and no explanation. got \(service.phase)")
            return
        }
        XCTAssertGreaterThan(shields.reapplyCallCount, 0,
                             "the earn-back is enforced by shields — a window with no blocking is not a consequence, and a phase change alone would let a fix that moved the label without moving the lock pass")
    }

    // MARK: - 2. A fresh denial changes nothing

    /// The control that keeps test 1 from degenerating into "re-probe, then trust
    /// anything". The stored verdict is `false` and the probe agrees: reads are still
    /// denied. Everything must behave exactly as it did before re-verification existed.
    ///
    /// The mock reports 12,000 steps — enough to discharge a 10,000 goal — precisely so
    /// that accepting an unverified service's numbers would be visible here. An
    /// unverified service's totals are zeros dressed as data (audit P0-4).
    func testAReProbeThatStillFindsNoAccessLeavesEverythingAsItWas() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000, storedVerdict: false)

        health.probeVerdict = false
        health.stepsToday = 12_000

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(storedVerdictInAppGroup(), false,
                       "a probe that found no access must leave the refusal standing — flipping it here would arm a lock behind a goal HealthKit has just confirmed it cannot measure")
        XCTAssertEqual(currentInAppGroup(), 4_000, accuracy: 0.001,
                       "a service that cannot prove it can read must not be believed when it says the goal is met — accepting 12,000 here discharges a real obligation on a number HealthKit never confirmed")

        service.chooseFitnessEarnBack()

        XCTAssertEqual(service.phase, .earlyExit,
                       "P0-4, unchanged: a member whose reads are denied clears out as a plain early exit rather than being locked behind a goal that reads 0 forever")
        XCTAssertEqual(shields.reapplyCallCount, 0,
                       "and no shields go back up — this is the lockout itself, whatever phase the state machine reports")
    }

    // MARK: - 3. Absence is not trust

    /// The key is ABSENT, which is the state `requestAuthorization()`'s catch branch
    /// leaves behind: `isAuthorized = false` written, App Group key never touched. A
    /// member reaches it when Health is restricted by Screen Time or an MDM profile and
    /// the restriction is later lifted.
    ///
    /// `reverifyCallCount` is the assertion doing the work, and it has to be. With the
    /// key absent, the pre-existing fallback (`probed ?? hasVerifiedReadAccess`) already
    /// let an optimistic mock through, so the refreshed figure alone would look the same
    /// whether or not a probe ever ran. Only the call count and the resulting RECORD
    /// distinguish "asked and was told yes" from "assumed yes".
    func testAnAbsentVerdictIsReProbedRatherThanAssumed() async {
        startStepsSession(target: 15_000, stepsAtStart: 0, storedVerdict: nil)
        XCTAssertNil(storedVerdictInAppGroup(),
                     "precondition: the key must be absent — this test is about the branch where nothing was ever recorded, not the explicit-false one")

        health.probeVerdict = true
        health.stepsToday = 9_000

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(health.reverifyCallCount, 1,
                       "an absent verdict is not evidence of access, it is the absence of evidence — proceeding on it without probing is the same class of guess as P0-4, and leaves the member with no recorded verdict for the next decision either")
        XCTAssertEqual(storedVerdictInAppGroup(), true,
                       "the probe's answer must become the record — a re-verification that decides privately and writes nothing leaves chooseFitnessEarnBack reading the same absence forever, since it holds no reference to any service")
    }

    // MARK: - 4. The healthy path pays for nothing

    /// A member whose access is on record as verified must not be charged a HealthKit
    /// round trip on every session break. The re-probe is a repair for a stale verdict,
    /// not a routine.
    ///
    /// The progress assertion is here so this cannot be satisfied by skipping the whole
    /// refresh: the figures must still be fresh, only the verdict is left alone.
    func testAVerifiedMemberIsNotReProbed() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000, storedVerdict: true)

        health.probeVerdict = false   // would flip the verdict if it were ever consulted
        health.stepsToday = 7_000

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(health.reverifyCallCount, 0,
                       "a verdict already on record as true needs no probe — re-probing here adds a HealthKit round trip to the latency of every fitness exit decision, on the path taken by every member whose access works")
        XCTAssertEqual(storedVerdictInAppGroup(), true,
                       "and nothing may disturb a good verdict")
        XCTAssertEqual(currentInAppGroup(), 7_000, accuracy: 0.001,
                       "§4.2 still applies on this path — skipping the refresh entirely would satisfy the call-count assertion above and delete the feature")
    }

    // MARK: - 5. A probe that could not run invents nothing

    /// The fail-safe, in its sharpest form. The verdict is ABSENT, the service knows it
    /// cannot read, and the probe cannot run at all — the shape of
    /// `HKHealthStore.isHealthDataAvailable()` returning false, where the real service
    /// returns its standing answer and deliberately writes nothing.
    ///
    /// Two claims: `true` is never written without a successful probe, and a probe that
    /// taught us nothing does not get to change the record in EITHER direction. The
    /// member clears out — which costs them one unlocked window — rather than being held
    /// behind a goal nothing can measure.
    func testAProbeThatCannotRunLeavesTheRecordUntouchedAndTheMemberClearsOut() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000, storedVerdict: nil)

        health.verifiedReadAccess = false   // restricted: the service knows it cannot read
        health.probeVerdict = nil           // and the probe cannot run to say otherwise
        health.stepsToday = 12_000

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(health.reverifyCallCount, 1,
                       "precondition: it must have TRIED — the assertions below are about what a failed probe may write, which means nothing unless a probe was attempted")
        XCTAssertNil(storedVerdictInAppGroup(),
                     "a probe that could not run learned nothing, and a verdict written without evidence is the guess P0-4 was — writing true here arms a lock on no evidence at all, writing false records a denial no one made")
        XCTAssertEqual(currentInAppGroup(), 4_000, accuracy: 0.001,
                       "and the figures stay as they were — 12,000 from a service that cannot prove it can read would discharge a real obligation on a number HealthKit never confirmed")

        service.chooseFitnessEarnBack()

        XCTAssertEqual(service.phase, .earlyExit,
                       "the member clears out rather than being locked behind a goal nothing can measure — one unlocked window is the cheap side of this trade")
        XCTAssertEqual(shields.reapplyCallCount, 0,
                       "and no shields go back up")
        XCTAssertGreaterThan(shields.clearCallCount, 0,
                             "the shields must come down — leaving them up IS the lockout, whatever phase is reported")
    }
}
