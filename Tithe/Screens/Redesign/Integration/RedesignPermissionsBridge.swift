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

    /// The three service facts mapped to outcomes, pure so tests pin them directly rather than
    /// only through a live service (final review I-3): the settled denied line comes from
    /// `PermissionsSequence.deniedLine(for:)`, never the prototype's fixture line.
    static func screenTimeOutcome(isAuthorized: Bool, lastFailure: FocusAuthorizationFailure?) -> PermissionOutcome {
        isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .screenTime(lastFailure ?? .cancelled)))
    }
    static func notificationsOutcome(isAuthorized: Bool) -> PermissionOutcome {
        isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .notifications))
    }
    static func healthOutcome(isAuthorized: Bool) -> PermissionOutcome {
        isAuthorized ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .health))
    }

    /// Production wiring: the same calls `PermissionsSequenceView.primaryTapped` makes
    /// (`:797-820`), with the outcome read from each service's own fact afterwards through the
    /// pure mappings above (FD-10, ruling PR-2). Off the Fitness path Health is never requested
    /// (R18) and reports granted so the sequence moves on.
    static func live(focus: FocusAuthorizationService, notifications: NotificationService, health: HealthKitService, includesHealth: Bool) -> RedesignPermissionsBridge {
        RedesignPermissionsBridge(
            requestScreenTime: { @MainActor in
                await focus.requestAuthorization()
                return Self.screenTimeOutcome(isAuthorized: focus.isAuthorized, lastFailure: focus.lastFailure)
            },
            requestNotifications: { @MainActor in
                await notifications.requestAuthorization()
                return Self.notificationsOutcome(isAuthorized: notifications.isAuthorized)
            },
            requestHealth: includesHealth ? { @MainActor in
                await health.requestAuthorization()
                return Self.healthOutcome(isAuthorized: health.isAuthorized)
            } : { .granted }
        )
    }
}
