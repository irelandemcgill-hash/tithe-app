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
}
