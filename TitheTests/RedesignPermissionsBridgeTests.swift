import XCTest
@testable import Tithe

/// Part 2 plan 1, Task 4. `RedesignPermissionsBridge` is a pure dispatcher between
/// `PermissionsScreen.Step` (redesign, one permission ask per step) and the three shipped
/// permission services `PermissionsSequenceView.swift` reaches (`:797,804,813`). Tested with
/// recording closures rather than the real services — `FocusAuthorizationService` has a
/// protocol (`FocusAuthorizationServiceProtocol`, `FocusAuthorizationService.swift:132`) but
/// `NotificationService`/`HealthKitService` do not, so closures are the uniform seam for all
/// three (brief's own recommendation).
final class RedesignPermissionsBridgeTests: XCTestCase {
    func test_eachStepCallsExactlyItsService() async {
        var calls: [String] = []
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.append("screenTime") },
                                               requestNotifications: { calls.append("notifications") },
                                               requestHealth: { calls.append("health") })
        await bridge.request(.screenTime); await bridge.request(.notifications); await bridge.request(.health); await bridge.request(.done)
        XCTAssertEqual(calls, ["screenTime", "notifications", "health"], ".done requests nothing")
    }

    /// `.done` in isolation requests nothing — the empty-calls half of the dispatcher's
    /// contract, kept as its own assertion so a regression that makes `.done` fall through to
    /// a real service fails immediately rather than being masked by the ordering assertion
    /// above.
    func test_doneRequestsNothing() async {
        var calls: [String] = []
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.append("screenTime") },
                                               requestNotifications: { calls.append("notifications") },
                                               requestHealth: { calls.append("health") })
        await bridge.request(.done)
        XCTAssertEqual(calls, [])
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
        await bridge.request(.health)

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
        await bridge.request(.health)

        XCTAssertTrue(health.isAuthorized, "requestHealth must reach the real service when includesHealth is true")
    }
}
