import Foundation

/// Plan 1b, Task 3. Drives `PermissionsScreen` from real permission outcomes: one request per
/// tap, a denial stays on the step and shows its line, a grant advances via
/// `PermissionsScreen.next(after:includesHealth:)`, and the Done checklist is derived from the
/// services' own facts (never from the request's return value) the moment the flow ARRIVES at
/// Done — matching `PermissionsSequenceView`'s own I1 read-live discipline
/// (`PermissionsSequenceView.swift:193-202`).
@MainActor
final class RedesignPermissionsFlowModel: ObservableObject {
    @Published private(set) var screen: PermissionsScreenState
    private let bridge: RedesignPermissionsBridge
    private let facts: () -> (screenTime: Bool, notifications: Bool, health: Bool)
    private var hasCompleted = false

    init(bridge: RedesignPermissionsBridge, includesHealth: Bool,
         facts: @escaping () -> (screenTime: Bool, notifications: Bool, health: Bool),
         initialStep: PermissionsStep = .screenTime, initialDeniedLine: String? = nil) {
        self.bridge = bridge
        self.facts = facts
        screen = .init(step: initialStep, includesHealth: includesHealth, isRequesting: false, deniedLine: initialDeniedLine, checklist: [])
        if initialStep == .done { screen.checklist = Self.rows(includesHealth: includesHealth, facts: facts()) }
    }

    /// Returns true when Done's primary was tapped (the flow is complete).
    ///
    /// Final review I-2: `skip()`/`back()` are synchronous and can run while this request is
    /// still awaiting a service, so the step the outcome answers may not be the step that is
    /// current once the await returns. The pre-await step is captured in `step`, and the
    /// outcome is applied only when `screen.step` still equals it after the await; a stale
    /// outcome (a grant that arrives after Later, a denial that arrives after Back) is
    /// discarded rather than moved or pinned onto whatever step the member is on by then.
    /// `isRequesting` is always cleared. `screen` is written exactly once per call (M-11) via
    /// one `next` copy rather than several field writes, so no intermediate state is published.
    func tapPrimary() async -> Bool {
        guard !screen.isRequesting else { return false }
        if screen.step == .done {
            // M-6 latch: Done's primary must complete the flow exactly once even if two taps
            // land before the container advances past this screen.
            guard !hasCompleted else { return false }
            hasCompleted = true
            return true
        }
        screen.isRequesting = true
        let step = screen.step
        let outcome = await bridge.request(step)
        var next = screen
        next.isRequesting = false
        if next.step == step {
            switch outcome {
            case .granted:
                next.deniedLine = nil
                if let advanced = PermissionsScreen.next(after: step, includesHealth: next.includesHealth) {
                    next.step = advanced
                    if advanced == .done { next.checklist = Self.rows(includesHealth: next.includesHealth, facts: facts()) }
                }
            case .denied(let line):
                next.deniedLine = line
            }
        }
        screen = next
        return false
    }

    /// Not now (steps 2, 3) / Later. A no-op on step 1 (nothing to skip past — Screen Time is
    /// the one requirement) and on Done (nothing left to advance to).
    func skip() {
        guard screen.step != .screenTime, screen.step != .done else { return }
        screen.deniedLine = nil
        move(to: PermissionsScreen.next(after: screen.step, includesHealth: screen.includesHealth))
    }

    func back() {
        screen.deniedLine = nil
        if let previous = PermissionsScreen.previous(before: screen.step, includesHealth: screen.includesHealth) {
            screen.step = previous
        }
    }

    private func move(to next: PermissionsStep?) {
        guard let next else { return }
        screen.step = next
        if next == .done { screen.checklist = Self.rows(includesHealth: screen.includesHealth, facts: facts()) }
    }

    /// Ruling PR-3: granted rows carry the prototype's labels (`PermissionsScreen.Copy.stateOn`/
    /// `.stateShieldOnly`, ruling Q1 — no string is duplicated); a not-granted row reads the
    /// settled `CopyBank.Permissions.Done.stateOff` `connectedRows` already carries.
    static func rows(includesHealth: Bool, facts: (screenTime: Bool, notifications: Bool, health: Bool)) -> [PermissionsChecklistRow] {
        let shipped = PermissionsSequence.connectedRows(includesFitness: includesHealth, screenTimeGranted: facts.screenTime,
                                                        notificationsGranted: facts.notifications, healthVerified: facts.health)
        return shipped.map { row in
            let onLabel = row.name == CopyBank.Permissions.Done.rowNotifications
                ? PermissionsScreen.Copy.stateShieldOnly
                : PermissionsScreen.Copy.stateOn
            return PermissionsChecklistRow(name: row.name, state: row.granted ? onLabel : row.state, granted: row.granted)
        }
    }
}
