import Foundation

/// Plan 1b, Task 3. `PermissionsScreen` asks one permission per step; the shipped
/// `PermissionsSequenceView` reaches three services. This is the only place they meet.
///
/// `PermissionOutcome` supersedes the plan 1 bridge's `Void`-returning closures: Task 4's
/// bridge only DISPATCHED to a service, leaving the model layer above to re-read the service's
/// own `isAuthorized` afterwards. Task 3 folds that read into the bridge itself so
/// `RedesignPermissionsFlowModel` never touches a service directly — the outcome IS the
/// service's own fact, read right after the request completes, never the request's return
/// value (services here are non-throwing `async -> Void`).
enum PermissionOutcome: Equatable {
    case granted
    case denied(line: String)
}

struct RedesignPermissionsBridge {
    var requestScreenTime: () async -> PermissionOutcome
    var requestNotifications: () async -> PermissionOutcome
    var requestHealth: () async -> PermissionOutcome

    @MainActor
    func request(_ step: PermissionsStep) async -> PermissionOutcome {
        switch step {
        case .screenTime: return await requestScreenTime()
        case .notifications: return await requestNotifications()
        case .health: return await requestHealth()
        case .done: return .granted
        }
    }

    /// Production wiring: the same calls `PermissionsSequenceView.primaryTapped` makes
    /// (`:797-820`), with the outcome read from each service's own fact afterwards, and the
    /// denied line from `PermissionsSequence.deniedLine` (FD-10, ruling PR-2). Off the Fitness
    /// path Health is never requested (R18) and reports granted so the sequence moves on.
    static func live(focus: FocusAuthorizationService, notifications: NotificationService, health: HealthKitService, includesHealth: Bool) -> RedesignPermissionsBridge {
        RedesignPermissionsBridge(
            requestScreenTime: { @MainActor in
                await focus.requestAuthorization()
                return focus.isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .screenTime(focus.lastFailure ?? .cancelled)))
            },
            requestNotifications: { @MainActor in
                await notifications.requestAuthorization()
                return notifications.isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .notifications))
            },
            requestHealth: includesHealth ? { @MainActor in
                await health.requestAuthorization()
                return health.isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .health))
            } : { .granted }
        )
    }
}
