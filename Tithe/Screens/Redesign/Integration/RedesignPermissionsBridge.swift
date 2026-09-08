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
    ///
    /// Ruling R18 (final-review wave): the shipped sequence asks Health only on the Fitness
    /// path (`PermissionsSequence.steps(includesFitness:)`,
    /// `Tithe/Screens/PermissionsSequenceView.swift:78-84` — the step is omitted entirely
    /// unless `selectedMethod == .wellbeing`). `PermissionsScreen` has no path input of its
    /// own, so it still WALKS the Health step visually on every path; `includesHealth` is the
    /// seam that stops the actual OS prompt from firing off that path. `requestHealth` becomes
    /// a no-op `{}` when `includesHealth` is false — recorded as a screen-owner item in
    /// `.planning/redesign/must-fix-before-c7.md` (the step still shows, no OS prompt, on
    /// Future/Cause).
    static func live(focus: FocusAuthorizationService, notifications: NotificationService, health: HealthKitService, includesHealth: Bool) -> RedesignPermissionsBridge {
        RedesignPermissionsBridge(requestScreenTime: { await focus.requestAuthorization() },
                                  requestNotifications: { await notifications.requestAuthorization() },
                                  requestHealth: includesHealth ? { await health.requestAuthorization() } : {})
    }
}
