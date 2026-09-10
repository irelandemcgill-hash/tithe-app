import XCTest
import HealthKit
@testable import Tithe

/// SEAM: a HealthKit read-access denial → `AppGroup.Keys.healthReadsVerified` →
/// `SessionService.chooseFitnessEarnBack`'s refusal to lock.
///
/// Audit P0-4 lived in the agreement between two halves, each plausible alone:
///
///   1. `HKHealthStore.requestAuthorization` does NOT throw when a member denies
///      READ access. Apple hides read status deliberately, so at that call site a
///      denial and a grant are the same event. The app read it as a grant.
///   2. `chooseFitnessEarnBack` will happily arm a lock behind a fitness goal.
///
/// Together: a member taps "Don't Allow", breaks a session, chooses "Move to
/// unlock now", and is locked behind a step goal whose progress every fetch
/// resolves to `?? 0`. The goal cannot be met. They sit blocked for the whole
/// window and are then handed a carry-forward debt they had no way to avoid. The
/// founder hit exactly this on a device walkthrough.
///
/// WHY THIS FILE EXISTS. The downstream half is already pinned:
/// `SessionServiceTests.testEarnBack_refusesToLock_whenHealthReadsAreUnverified`
/// proves that a `false` in `healthReadsVerified` makes the earn-back clear out as
/// a plain early exit. But it WRITES that `false` itself. Nothing proved that a
/// real denial ever produces it — and that upstream half is where the bug was.
///
/// It was untestable by construction. `HealthKitService.requestAuthorization()`
/// and `probeReadAccess()` both open with `#if DEBUG`, and the scheme's TestAction
/// builds Debug, so the denial-detection path existed in no binary a test could
/// execute — and the DEBUG stub hardcoded precisely the pre-fix behaviour. The
/// `#if DEBUG` is not removable: HealthKit returns nothing usable on Simulator and
/// the app would be unwalkable there. So the two DECISIONS were hoisted out from
/// behind it instead, leaving only device I/O inside:
/// `HealthKitService.healthReadsAreVerified(probeError:)` and
/// `applyReadVerification(_:)`. This file tests those.
///
/// WHAT THE FIRST FOUR TESTS ACTUALLY ARE — stated plainly, because their names
/// imply more than they deliver. `healthReadsAreVerified(probeError:)` is a single
/// nil-check. It is not a classification, and it never was: the pre-refactor code
/// returned `false` for EVERY error and read the `HKError` code only to choose
/// which log line to write. So "denied → false", "notDetermined → false" and
/// "arbitrary error → false" all exercise the same one line today, and they do not
/// discriminate between kinds of error. What they pin is the CONTRACT: no error,
/// of any kind, is ever treated as a grant. The edit this function will attract is
/// "an unrecognized error probably isn't a denial, so let it through" — that guess
/// is what P0-4 was — and a per-code exemption of that shape fails exactly the one
/// test for the code it exempts while leaving the others green. Three inputs, one
/// line, three distinct mutants.
///
/// THE SECOND DOOR (tests 9-10). The guard has two branches and the fix above only
/// feeds one of them. When the App Group key is ABSENT, `chooseFitnessEarnBack` asks
/// the live service instead — and that ask was broken. `hasVerifiedReadAccess` was
/// declared only in a protocol extension, which Swift dispatches statically, so a read
/// through `SessionService`'s `HealthKitServiceProtocol?` reference always got the
/// extension's optimistic `true`. A member reaches that branch when Health is
/// restricted by Screen Time or MDM: `requestAuthorization()` THROWS, and its catch
/// branch leaves the key absent. Tests 9 and 10 pin the requirement that makes the ask
/// real.
///
/// LIMITATIONS, so no one reads more into this file than it holds:
///   • It does not prove HealthKit reports `errorAuthorizationDenied` on a real
///     denial. That is Apple's behaviour on a physical device and no simulator
///     test can observe it; it is covered only by a device walkthrough.
///   • It does not prove `probeReadAccess()` routes its query error into
///     `healthReadsAreVerified(probeError:)`, because that call lives in the
///     device-only `#else` branch. What it does prove is that the decision the
///     branch now delegates to is correct and reachable.
///   • It has no control for the POSITIVE direction — nothing here proves a
///     VERIFIED member still gets locked in. A mutant that made
///     `chooseFitnessEarnBack` clear out unconditionally would pass every test in
///     this file. That control is deliberately absent: the success path builds
///     `Auth.auth().currentUser` and spawns a live `FitnessConsequenceService`
///     trigger, which no test in this suite drives. Test 7 is the nearest
///     substitute and is weaker — it pins the STATE a grant writes, not what
///     `SessionService` then does with it.
@MainActor
final class HealthAuthorizationSeamTests: XCTestCase {

    private var service: HealthKitService!

    override func setUp() {
        super.setUp()
        clearSeamKeys()
        service = HealthKitService()
    }

    override func tearDown() {
        clearSeamKeys()
        service = nil
        super.tearDown()
    }

    /// `HealthKitService` and `SessionService` both read the REAL App Group, not an
    /// injected store, so every key either one touches has to be purged around each
    /// test or a neighbouring suite decides our outcome.
    ///
    /// `healthReadsVerified` is the key under test. The session keys are written by
    /// `startSessionWithoutShields` in the join test; `selectedMethod` decides which
    /// exit-decision branch `confirmEarlyExit` takes; `earlyExitRequested` and
    /// `consequenceTriggeredSessionId` are guards that silently change the outcome
    /// when they survive from another test; `activeFitnessDebt` is swept by
    /// `reconcile()` (second statement, after the pre-onboarding gate — so the
    /// sweep does not happen at all while onboarding is incomplete).
    private func clearSeamKeys() {
        for key in [
            AppGroup.Keys.healthReadsVerified,
            AppGroup.Keys.sessionScheduledEnd,
            AppGroup.Keys.sessionStartedAt,
            AppGroup.Keys.sessionActiveTargetSeconds,
            AppGroup.Keys.sessionActiveAppNames,
            AppGroup.Keys.sessionActiveSource,
            AppGroup.Keys.sessionIsActive,
            AppGroup.Keys.earlyExitRequested,
            AppGroup.Keys.activeFitnessDebt,
            AppGroup.Keys.selectedMethod,
            AppGroup.Keys.consequenceTriggeredSessionId,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    /// The denial HealthKit reports on a real device, synthesized.
    ///
    /// `HKError` is a `_BridgedStoredNSError`, so an `NSError` in `HKErrorDomain`
    /// bridges back across `as? HKError` with its code intact. Test 5 is what proves
    /// that claim rather than assuming it — if the bridge ever stopped working these
    /// fixtures would silently degrade into "some arbitrary error" and tests 2 and 3
    /// would stop testing what their names say.
    private func healthKitError(_ code: HKError.Code) -> NSError {
        NSError(domain: HKErrorDomain, code: code.rawValue)
    }

    // MARK: - 1-4. The verdict: no error is ever a grant

    /// A probe query that came back without an error means reads work — including
    /// when it returned no samples at all, which is just a member who has not walked
    /// yet. This is the only input in the whole space that yields `true`, and it is
    /// what keeps the fix from degenerating into "never allow a fitness earn-back".
    func testAProbeThatSucceededVerifiesReads() {
        XCTAssertTrue(HealthKitService.healthReadsAreVerified(probeError: nil),
                      "a probe query that returned without an error is the ONLY evidence we get that reads work — refusing it would make the fitness earn-back permanently unreachable for everyone")
    }

    /// The denial itself. On a device this is what "Don't Allow" finally looks like,
    /// several steps after the `requestAuthorization` call that stayed silent about
    /// it.
    func testAnAuthorizationDeniedProbeErrorRefusesToVerify() {
        let denied = healthKitError(.errorAuthorizationDenied)

        XCTAssertFalse(HealthKitService.healthReadsAreVerified(probeError: denied),
                       "errorAuthorizationDenied is the one channel Apple leaves open to detect a READ denial — treating it as verified is audit P0-4 exactly, and locks the member behind a goal that can never be measured")
    }

    /// Not-determined is the same harm by a different route: the member has not
    /// answered the prompt, so we equally cannot measure them.
    func testAnAuthorizationNotDeterminedProbeErrorRefusesToVerify() {
        let notDetermined = healthKitError(.errorAuthorizationNotDetermined)

        XCTAssertFalse(HealthKitService.healthReadsAreVerified(probeError: notDetermined),
                       "an unanswered authorization prompt is not a grant — arming a lock against it produces the same unmeetable goal as an outright denial")
    }

    /// The fail-safe, and the assertion most worth keeping. An error this code has
    /// never seen is not evidence that reads work; it is the absence of evidence.
    /// Because this verdict gates a LOCKOUT, ambiguity has to resolve against
    /// locking.
    func testAnUnrecognizedProbeErrorRefusesToVerify() {
        let unrecognized = NSError(domain: "com.tithe.tests.NotAHealthKitError", code: 42)

        XCTAssertFalse(HealthKitService.healthReadsAreVerified(probeError: unrecognized),
                       "an error we cannot classify is not a grant — this verdict gates a lockout, so anything short of a clean probe must fail safe")
    }

    // MARK: - 5. The fixtures in tests 2 and 3 are what they claim to be

    /// Guards this file's own fixtures rather than production behaviour.
    ///
    /// `HKError` cannot be constructed directly as a plain value here, so tests 2
    /// and 3 synthesize `NSError`s in `HKErrorDomain`. If that did not bridge, those
    /// two tests would still pass — but only because they had quietly become
    /// duplicates of test 4, testing "arbitrary error" under a name that promises a
    /// denial. `probeReadAccess()` performs this same `as? HKError` read to choose
    /// its log line, so the bridge is real production surface too.
    func testASynthesizedNSErrorBridgesBackToHKErrorWithItsCodeIntact() {
        let denied: Error = healthKitError(.errorAuthorizationDenied)
        let notDetermined: Error = healthKitError(.errorAuthorizationNotDetermined)

        XCTAssertEqual((denied as? HKError)?.code, .errorAuthorizationDenied,
                       "if an NSError in HKErrorDomain stops bridging to HKError, the denial fixtures above silently decay into generic errors and stop testing the case they are named for")
        XCTAssertEqual((notDetermined as? HKError)?.code, .errorAuthorizationNotDetermined,
                       "same for the not-determined fixture — the bridge is what gives these tests their meaning")
    }

    // MARK: - 6-7. The verdict becomes state

    /// A denial has to land in three places, and the App Group write is the one that
    /// matters off-device: `SessionService` holds no reference to this service and
    /// reads that key directly before it will arm an earn-back lock.
    ///
    /// The key must be an explicit `false`, not merely absent. `chooseFitnessEarnBack`
    /// treats an ABSENT key as permission to proceed, so a version of this that
    /// removed the key instead of writing `false` would ARM the lock rather than block
    /// it. Mutation M4 showed exactly that: clearing the key flipped this file's join
    /// test from `.earlyExit` to `.fitnessConsequenceActive`.
    func testApplyingADenialWritesTheStateThatBlocksTheLock() {
        service.applyReadVerification(false)

        XCTAssertEqual(AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool, false,
                       "the denial must be written to the App Group as an explicit false — SessionService treats an ABSENT key as permission to proceed, so clearing it instead of writing false re-opens P0-4")
        XCTAssertFalse(service.isAuthorized,
                       "a service that reports itself authorized after a denial hands the same wrong answer to every caller holding a CONCRETE HealthKitService reference")
        XCTAssertFalse(service.errorMessage?.isEmpty ?? true,
                       "a denial must leave a non-empty explanation on the service — though nothing renders errorMessage today, so this pins the state, not anything the member currently sees")
    }

    /// The other side, and the reason the DEBUG branch routes through this same
    /// function: a grant must write an explicit `true`.
    ///
    /// This is not a full control — see the file's LIMITATIONS. It pins the state a
    /// grant produces, not what `SessionService` does with it.
    ///
    /// NOTE on the `errorMessage` assertion: it holds because `service` is freshly
    /// constructed in `setUp`, and `applyReadVerification` never SETS a message on a
    /// grant. It does not CLEAR one left by an earlier denial. That is pre-existing
    /// behaviour, unchanged by the refactor that extracted this function, and this
    /// test does not claim otherwise.
    func testApplyingAGrantWritesTheVerifiedState() {
        service.applyReadVerification(true)

        XCTAssertEqual(AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool, true,
                       "a verified grant must be written as an explicit true — this is the key that lets a member who DID authorize Health actually use the fitness earn-back")
        XCTAssertTrue(service.isAuthorized,
                      "a grant that does not set isAuthorized leaves every direct caller believing reads are unavailable")
        XCTAssertNil(service.errorMessage,
                     "a successful grant must not raise an error to a member who did nothing wrong")
    }

    // MARK: - 8. The join — the point of this file

    /// THE invariant, and the only test here that spans both components.
    ///
    /// `SessionServiceTests.testEarnBack_refusesToLock_whenHealthReadsAreUnverified`
    /// hand-writes `false` into `healthReadsVerified` and proves the earn-back then
    /// clears out. This test performs the identical sequence, except that the `false`
    /// is produced by `HealthKitService.applyReadVerification(false)` — the real
    /// upstream writer, fed the real denial verdict — instead of being asserted into
    /// existence. That closes the gap between the two halves: the state the
    /// downstream test DEPENDS on is now proven to be the state the upstream half
    /// actually PRODUCES.
    ///
    /// If this test passes and that one fails, the guard changed. If this one fails
    /// and that one passes, the writer drifted away from what the guard reads. They
    /// only mean anything together.
    func testADenialProducesExactlyTheStateTheEarnBackGuardRefusesOn() {
        // Upstream: the real writer, given the real verdict for a denied probe.
        let verdict = HealthKitService.healthReadsAreVerified(
            probeError: healthKitError(.errorAuthorizationDenied)
        )
        service.applyReadVerification(verdict)

        // Downstream: the sequence testEarnBack_refusesToLock_whenHealthReadsAreUnverified
        // runs, unchanged — but on state we did not write by hand.
        let shield = MockShieldEnforcement()
        let session = SessionService(store: MockSessionStore(),
                                     notificationService: MockNotificationService(),
                                     shieldService: shield)
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)

        session.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        session.requestEarlyExit()
        session.confirmEarlyExit()
        XCTAssertEqual(session.phase, .fitnessExitDecision,
                       "precondition: the member broke the session and is on the fitness exit-decision screen")

        session.chooseFitnessEarnBack()

        XCTAssertEqual(session.phase, .earlyExit,
                       "a member whose Health reads were DENIED must clear out as a plain early exit — this is the whole of P0-4: locking here holds them behind a goal that reads 0 forever, then bills them for failing it")
        XCTAssertGreaterThan(shield.clearCallCount, 0,
                             "the shields must come down when the goal cannot be observed — leaving them up is the lockout itself, regardless of which phase the state machine reports")
    }

    // MARK: - 9-10. The second door: the guard must actually reach the live service

    /// A service that knows perfectly well it cannot read.
    ///
    /// Declared with an explicit `hasVerifiedReadAccess` so the protocol's default
    /// cannot answer for it. If dispatch is working, `SessionService` sees `false`.
    private final class UnverifiedHealthService: HealthKitServiceProtocol {
        var stepsToday: Double = 0
        var exerciseMinutesToday: Double = 0
        var activeCaloriesToday: Double = 0
        var hasVerifiedReadAccess: Bool { false }
        func refreshAll() async {}
        func hasFulfilledFitnessGoal(_ goal: FitnessGoal) -> Bool { false }

        /// R10 (2026-09-10 amendment) test seam: settable so a test can assert
        /// `settleDeliveredFitnessDebtIfNeeded()`'s unverified-access guard blocks
        /// settlement even when this would otherwise satisfy the debt outright.
        /// Declared EXPLICITLY for the same reason as `hasVerifiedReadAccess`
        /// above: read through a `HealthKitServiceProtocol` reference, this must
        /// dispatch dynamically, not resolve to the extension's always-0 default.
        var deliveredTotal: Double = 0
        func fetchTotal(for type: FitnessGoalType, from start: Date, to end: Date) async -> Double {
            deliveredTotal
        }
    }

    /// `hasVerifiedReadAccess` must be a PROTOCOL REQUIREMENT, not an extension-only
    /// member, or a conformer's own answer is unreachable through the protocol.
    ///
    /// Swift dispatches extension-only members statically, on the STATIC type of the
    /// reference. `SessionService.healthKitService` is typed
    /// `HealthKitServiceProtocol?`, so while `hasVerifiedReadAccess` lived only in the
    /// extension, every read through that reference resolved to the extension's
    /// optimistic `true` — the concrete override was never reached, no matter what the
    /// real service knew.
    ///
    /// This test must go through the existential to mean anything. Called on the
    /// concrete type it passes either way, which is exactly why the divergence went
    /// unnoticed.
    func testTheReadAccessAnswerSurvivesBeingAskedThroughTheProtocol() {
        let service: HealthKitServiceProtocol = UnverifiedHealthService()

        XCTAssertFalse(service.hasVerifiedReadAccess,
                       "asked through HealthKitServiceProtocol, a service that cannot read must still say so — if this returns true the member's real state is being overwritten by the protocol's optimistic default, and every lockout guard downstream is reading a constant")
    }

    /// The harm the static dispatch caused, at the seam where it lands.
    ///
    /// This is the shape a member hits when Health is restricted by Screen Time or an
    /// MDM profile: `requestAuthorization()` THROWS, so its catch branch runs — which
    /// sets `isAuthorized = false` but leaves the App Group key ABSENT. The guard's
    /// absent branch is then the only thing standing between that member and a lockout
    /// behind a goal that reads 0 forever.
    ///
    /// So: key absent, service wired, service says it cannot read. Before
    /// `hasVerifiedReadAccess` became a protocol requirement this armed the lock.
    ///
    /// NOTE this deliberately does NOT write `healthReadsVerified` — the absence is
    /// the whole scenario. Test 8 covers the explicit-false path.
    func testAWiredServiceThatCannotReadBlocksTheLockEvenWithNoAppGroupKey() {
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified),
                     "precondition: the key must be absent — this test is about the fallback branch, not the explicit-false one")

        let shield = MockShieldEnforcement()
        let session = SessionService(store: MockSessionStore(),
                                     notificationService: MockNotificationService(),
                                     shieldService: shield)
        // Exactly how TitheApp wires it: assigned into a HealthKitServiceProtocol?.
        session.healthKitService = UnverifiedHealthService()
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)

        session.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        session.requestEarlyExit()
        session.confirmEarlyExit()
        XCTAssertEqual(session.phase, .fitnessExitDecision,
                       "precondition: the member broke the session and is on the fitness exit-decision screen")

        session.chooseFitnessEarnBack()

        XCTAssertEqual(session.phase, .earlyExit,
                       "a wired service reporting it cannot read must block the lock even with no App Group key — this is P0-4 through its second door: the throw path leaves the key absent, and a member with Health restricted by Screen Time or MDM gets locked behind a goal that reads 0 forever")
        XCTAssertGreaterThan(shield.clearCallCount, 0,
                             "the shields must come down here too — the member never denied anything explicitly, which is precisely why this path was easy to miss")
    }

    // MARK: - 11. settleDeliveredFitnessDebtIfNeeded(), through the existential

    /// R10 fix round, issue 9: `deliveredTotal` on `UnverifiedHealthService` was
    /// declared but never read by a test. This is that test: it sets the total
    /// far above the gap and asserts the unverified-access guard in
    /// `settleDeliveredFitnessDebtIfNeeded()` still blocks settlement when the
    /// service is held through the `HealthKitServiceProtocol?` existential, the
    /// exact reference type `SessionService.healthKitService` is, and the exact
    /// shape the earlier tests in this file exist to cover for
    /// `hasVerifiedReadAccess`.
    func testSettleDeliveredFitnessDebtIfNeeded_unverifiedThroughExistential_leavesDebtUntouched() async {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = UnverifiedHealthService()
        health.deliveredTotal = 999_999
        let session = SessionService(store: MockSessionStore(),
                                     notificationService: MockNotificationService(),
                                     shieldService: MockShieldEnforcement())
        session.healthKitService = health

        await session.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(),
                        "an existential reference that cannot read must block settlement, however high its delivered total reads")
        XCTAssertTrue(FitnessDebtManager.loadHistory().isEmpty)
    }
}
