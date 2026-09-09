import XCTest
@testable import Tithe

/// Plan 1b, Task 3. `RedesignPermissionsBridge` is a pure dispatcher between `PermissionsStep`
/// (redesign, one permission ask per step) and the three shipped permission services
/// `PermissionsSequenceView.swift` reaches (`:797,804,813`), returning `PermissionOutcome` —
/// the service's own fact read right after the request, never the request's return value.
/// Tested with recording closures rather than the real services — `FocusAuthorizationService`
/// has a protocol (`FocusAuthorizationServiceProtocol`, `FocusAuthorizationService.swift:132`)
/// but `NotificationService`/`HealthKitService` do not, so closures are the uniform seam for
/// all three (brief's own recommendation).
final class RedesignPermissionsBridgeTests: XCTestCase {
    func test_eachStepReturnsItsServicesOutcomeAndDoneRequestsNothing() async {
        var calls: [String] = []
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.append("st"); return .denied(line: "x") },
                                               requestNotifications: { calls.append("no"); return .granted },
                                               requestHealth: { calls.append("he"); return .granted })
        let a = await bridge.request(.screenTime), b = await bridge.request(.notifications), c = await bridge.request(.health), d = await bridge.request(.done)
        XCTAssertEqual(a, .denied(line: "x")); XCTAssertEqual(b, .granted); XCTAssertEqual(c, .granted); XCTAssertEqual(d, .granted)
        XCTAssertEqual(calls, ["st", "no", "he"])
    }

    /// Ruling R18 (final-review wave): `.live(...)` asks Health only on the Fitness path — the
    /// shipped `PermissionsSequence.steps(includesFitness:)` omits the step entirely off it
    /// (`Tithe/Screens/PermissionsSequenceView.swift:78-84`). `PermissionsScreen` has no path
    /// input, so the OS request itself is the seam: `includesHealth: false` must make
    /// `requestHealth` a genuine no-op, never touching the real service. `HealthKitService` has
    /// no protocol/mock seam (`RedesignPermissionsBridgeTests`'s own header note), so this uses
    /// a real instance and its own observable `isAuthorized` (false by default,
    /// `HealthKitService.swift:137`) as the recording mechanism: its DEBUG `requestAuthorization()`
    /// path sets `isAuthorized = true` synchronously (`HealthKitService.swift:203-212`), so if
    /// the bridge's `.request(.health)` reached the real service at all, this would flip true.
    @MainActor
    func test_liveWithIncludesHealthFalseNeverAuthorizesHealth() async {
        let health = HealthKitService()
        let focus = FocusAuthorizationService()
        XCTAssertFalse(health.isAuthorized, "precondition: HealthKitService starts unauthorized")

        let bridge = RedesignPermissionsBridge.live(focus: focus, notifications: NotificationService.shared,
                                                     health: health, includesHealth: false)
        _ = await bridge.request(.health)

        XCTAssertFalse(health.isAuthorized, "requestHealth must be a no-op when includesHealth is false")
    }

    /// The Fitness-path half of the same contract: `includesHealth: true` DOES reach the real
    /// service, so the no-op above is proven to be conditional on the flag, not a blanket no-op
    /// that happens to make the false case pass for the wrong reason.
    @MainActor
    func test_liveWithIncludesHealthTrueAuthorizesHealth() async {
        let health = HealthKitService()
        let focus = FocusAuthorizationService()
        XCTAssertFalse(health.isAuthorized, "precondition: HealthKitService starts unauthorized")

        let bridge = RedesignPermissionsBridge.live(focus: focus, notifications: NotificationService.shared,
                                                     health: health, includesHealth: true)
        _ = await bridge.request(.health)

        XCTAssertTrue(health.isAuthorized, "requestHealth must reach the real service when includesHealth is true")
    }

    /// Final review I-3: `.live`'s three denied branches had no test — the pure mappings this
    /// pins are the whole of PR-2 (the settled line on the real route). Also asserts none of
    /// the three denied lines is the prototype's fixture line, which the real route must never
    /// show (that line belongs to the seeded/DEBUG capture route only, `RedesignPermissionsFlow.swift`).
    /// Mutant (h): swapping the settled line in `screenTimeOutcome` for the fixture's literal
    /// text fails this test.
    func test_liveMappingsUseTheSettledDeniedLines() {
        XCTAssertEqual(RedesignPermissionsBridge.screenTimeOutcome(isAuthorized: false, lastFailure: nil),
                       .denied(line: PermissionsSequence.deniedLine(for: .screenTime(.cancelled))))
        XCTAssertEqual(RedesignPermissionsBridge.screenTimeOutcome(isAuthorized: false, lastFailure: .restricted),
                       .denied(line: PermissionsSequence.deniedLine(for: .screenTime(.restricted))))
        XCTAssertEqual(RedesignPermissionsBridge.notificationsOutcome(isAuthorized: false),
                       .denied(line: PermissionsSequence.deniedLine(for: .notifications)))
        XCTAssertEqual(RedesignPermissionsBridge.healthOutcome(isAuthorized: false),
                       .denied(line: PermissionsSequence.deniedLine(for: .health)))

        XCTAssertEqual(RedesignPermissionsBridge.screenTimeOutcome(isAuthorized: true, lastFailure: nil), .granted)
        XCTAssertEqual(RedesignPermissionsBridge.notificationsOutcome(isAuthorized: true), .granted)
        XCTAssertEqual(RedesignPermissionsBridge.healthOutcome(isAuthorized: true), .granted)

        let fixtureLine = ScreenFixtures.permissionsDeniedLine
        XCTAssertNotEqual(PermissionsSequence.deniedLine(for: .screenTime(.cancelled)), fixtureLine)
        XCTAssertNotEqual(PermissionsSequence.deniedLine(for: .notifications), fixtureLine)
        XCTAssertNotEqual(PermissionsSequence.deniedLine(for: .health), fixtureLine)
    }
}
