import Foundation

/// Part 2 plan 1, Task 4. `PermissionsScreen` asks one permission per step; the shipped
/// `PermissionsSequenceView` reaches three services. This is the only place they meet.
struct RedesignPermissionsBridge {
    var requestScreenTime: () async -> Void
    var requestNotifications: () async -> Void
    var requestHealth: () async -> Void

    @MainActor
    func request(_ step: PermissionsScreen.Step) async {
        switch step {
        case .screenTime: await requestScreenTime()
        case .notifications: await requestNotifications()
        case .health: await requestHealth()
        case .done: break
        }
    }

    /// Production wiring — the same three calls `PermissionsSequenceView` makes
    /// (`Tithe/Screens/PermissionsSequenceView.swift:797,804,813`):
    /// `focusAuthService.requestAuthorization()`, `NotificationService.shared.requestAuthorization()`,
    /// `healthKitService.requestAuthorization()`. All three are `async` and non-throwing
    /// (`FocusAuthorizationService.swift:277`, `NotificationService.swift:104`,
    /// `HealthKitService.swift:203`).
    static func live(focus: FocusAuthorizationService, notifications: NotificationService, health: HealthKitService) -> RedesignPermissionsBridge {
        RedesignPermissionsBridge(requestScreenTime: { await focus.requestAuthorization() },
                                  requestNotifications: { await notifications.requestAuthorization() },
                                  requestHealth: { await health.requestAuthorization() })
    }
}
