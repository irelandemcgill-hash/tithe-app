import XCTest
import FamilyControls
@testable import Tithe

/// The teeth (Slice 4, S4-1). A gate with a side door is not a gate: BOTH
/// start entry points must refuse through the one shared precondition.
@MainActor
final class SessionGateTests: XCTestCase {

    override func setUp() {
        super.setUp()
        // `startSession` refuses before it ever reaches `canStartSession` when
        // onboarding is incomplete (see SessionServiceTests.clearActiveSessionKeys) —
        // without this, `testStartSessionRefusesWhenAnObligationGates` would fail
        // for the wrong reason and never exercise the obligation gate at all.
        OnboardingStore().saveIsOnboardingComplete(true)
    }

    override func tearDown() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveAppNames)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        super.tearDown()
    }

    // `MockSessionStore` and `MockNotificationService` are declared (internal
    // access, no `private`) in TitheTests/SessionServiceTests.swift and shared
    // across the test target — same reuse SessionServiceTests/CalendarServiceTests
    // already establish. The gated `startSession` test refuses before reaching
    // any shield call, and `startSessionWithoutShields` never touches shields at
    // all, so the default (real) `shieldService` is never invoked by any test here.
    private func service(gated: Bool) -> SessionService {
        SessionService(store: MockSessionStore(), notificationService: MockNotificationService(), obligationGate: { gated })
    }

    func testStartSessionRefusesWhenAnObligationGates() {
        let s = service(gated: true)
        XCTAssertFalse(s.startSession(durationMinutes: 25, activitySelection: FamilyActivitySelection()))
        XCTAssertEqual(s.lastStartRefusal, .obligationOutstanding)
    }

    func testStartSessionWithoutShieldsRefusesToo() {
        // Mutant that must die: gate only startSession — the shield-less path
        // becomes the side door.
        let s = service(gated: true)
        XCTAssertFalse(s.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"]))
        XCTAssertEqual(s.lastStartRefusal, .obligationOutstanding)
    }

    func testAnUngatedStartProceeds() {
        let s = service(gated: false)
        XCTAssertTrue(s.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"]))
        XCTAssertNil(s.lastStartRefusal)
    }

    // MARK: - The invariant ConsequenceService.claimJustRecordedIfOwed depends on
    // (Tabs & Surfaces Task 7 fix round, review LOW-1)
    //
    // Every test above injects `obligationGate` as a bare boolean closure — it
    // pins that `canStartSession` OBEYS whatever the gate says, never that the
    // gate itself says the right thing for a real record. This test exercises
    // the REAL default shape (`ObligationPolicy.gatesNextSession` over a real
    // `ConsequenceStore`, only the store's UserDefaults suite swapped for
    // isolation) against one genuine unclaimed `.owed` record.
    //
    // Why this specific invariant matters elsewhere: `ConsequenceService
    // .claimJustRecordedIfOwed()` (Task 7) finds the MOST RECENT unclaimed
    // `.owed` record in the store and claims it, without threading a specific
    // record ID from the trigger call — safe only because a member cannot
    // reach a NEW consequence (and thus a fresh dismiss) while ANY unclaimed
    // `.owed` record still sits in the store. THIS test is what pins that a
    // single unclaimed `.owed` record actually blocks the next session start —
    // the property `claimJustRecordedIfOwed`'s "most recent" scan silently
    // assumes. If a future change to `obligationGate`'s default closure, to
    // `ObligationPolicy.gatesNextSession`, or to `ConsequenceStore
    // .outstandingOwed()`'s filter ever lets a session start with an unclaimed
    // `.owed` record still outstanding, this test fails — which is the signal
    // that `claimJustRecordedIfOwed`'s single-record assumption may no longer
    // hold and needs a second look, not that this test itself is stale.
    func testCanStartSessionBlocksOnARealUnclaimedOwedRecord_theInvariantClaimJustRecordedIfOwedDependsOn() {
        let suiteName = "test.sessionGate.obligationInvariant"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        testDefaults.removePersistentDomain(forName: suiteName)
        defer { testDefaults.removePersistentDomain(forName: suiteName) }

        let store = ConsequenceStore(defaults: testDefaults)
        let now = Date(timeIntervalSince1970: 1_800_000_000) // after witnessLaunchDate
        store.append(ConsequenceRecord(
            id: UUID(), triggeredAt: now, method: .future,
            amountOrGoal: 25, goalType: nil, outcome: .owed
        ))

        let s = SessionService(
            store: MockSessionStore(), notificationService: MockNotificationService(),
            obligationGate: { ObligationPolicy.gatesNextSession(records: store.outstandingOwed(), now: now) }
        )

        XCTAssertFalse(
            s.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"]),
            "a real unclaimed .owed record must block the next session start"
        )
        XCTAssertEqual(s.lastStartRefusal, .obligationOutstanding)
    }
}
