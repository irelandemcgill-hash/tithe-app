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
}
