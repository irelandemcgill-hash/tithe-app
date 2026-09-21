import SwiftUI

/// Plan 1b, Task 3. Thin renderer over `RedesignPermissionsFlowModel` — wires the model's
/// published `screen` and its three intents to `PermissionsScreen`'s four parameters. This is
/// the `.familyControls` case body (`RedesignOnboardingContainerView.swift`), replacing the
/// Task 2 placeholder.
///
/// Ruling Q2: `focus`/`health` come through `init` only, not `@EnvironmentObject` — the model
/// (and the bridge/facts closures it needs) must exist before `body` ever runs, and an
/// `@EnvironmentObject` cannot be read inside `init`. The container passes its own
/// `focusAuthService`/`healthKitService` (already `@EnvironmentObject` there) and
/// `includesHealth: state.selectedMethod == .wellbeing`.
struct RedesignPermissionsFlow: View {
    var onComplete: () -> Void
    @StateObject private var model: RedesignPermissionsFlowModel

    init(onComplete: @escaping () -> Void, focus: FocusAuthorizationService, health: HealthKitService, includesHealth: Bool) {
        self.onComplete = onComplete
        let seed = Self.seed()
        let bridge = Self.bridge(seed: seed, focus: focus, health: health, includesHealth: includesHealth)
        let facts = Self.facts(seed: seed, focus: focus, health: health)
        _model = StateObject(wrappedValue: RedesignPermissionsFlowModel(bridge: bridge, includesHealth: includesHealth, facts: facts,
                                                                        initialStep: seed?.step ?? .screenTime,
                                                                        initialDeniedLine: Self.initialDeniedLine(seed: seed)))
    }

    var body: some View {
        PermissionsScreen(state: model.screen,
                          primaryAction: { Task { if await model.tapPrimary() { onComplete() } } },
                          secondaryAction: { model.skip() },
                          backAction: { model.back() })
            // VoiceOver second wave (G8; STAGED, not granted): one screen redrawn per step. The
            // driver is the step alone, so a denied line or a request in flight announces nothing.
            .titheAnnouncesScreenChange(on: model.screen.step)
    }

    // MARK: DEBUG state seed
    //
    // `-titheSeedPermissions <step> [-titheSeedPermissionsDenied] [-titheSeedPermissionsGrants
    // 1,1,0]` (`OnboardingSeed.permissions(arguments:)`). Grants seed BOTH the outcomes the
    // bridge returns and the facts the Done rows read, so a denied capture can be walked on a
    // simulator, where `FocusAuthorizationService.requestAuthorization()` treats the request's
    // thrown error as a GRANT (`FocusAuthorizationService.swift:302-307`) rather than ever
    // reporting a denial on its own. Nothing on device.
    //
    // `seed()` returns nil unconditionally in Release, so `bridge`/`facts`/`initialDeniedLine`
    // below always take their live-service branch there; the seed-only helpers
    // (`seededBridge`) stay `#if DEBUG`-fenced so Release never names `ScreenFixtures` or
    // `OnboardingSeed` at all (`ReleaseFixtureBoundaryPinTests` sweeps both tokens).
    // Internal, not private: `initialDeniedLine(seed:)` below is internal too (final review
    // M-9's pin needs to call it), and a function cannot be more visible than a type in its
    // own signature.
    typealias Seed = (step: PermissionsStep, denied: Bool, grants: (Bool, Bool, Bool))

    private static func seed() -> Seed? {
        #if DEBUG
        return OnboardingSeed.permissions(arguments: ProcessInfo.processInfo.arguments)
        #else
        return nil
        #endif
    }

    private static func bridge(seed: Seed?, focus: FocusAuthorizationService, health: HealthKitService,
                               includesHealth: Bool) -> RedesignPermissionsBridge {
        #if DEBUG
        if let seed { return seededBridge(seed) }
        #endif
        return RedesignPermissionsBridge.live(focus: focus, notifications: NotificationService.shared, health: health, includesHealth: includesHealth)
    }

    private static func facts(seed: Seed?, focus: FocusAuthorizationService,
                              health: HealthKitService) -> () -> (screenTime: Bool, notifications: Bool, health: Bool) {
        if let seed { return { seed.grants } }
        return { (focus.isAuthorized, NotificationService.shared.isAuthorized, health.isAuthorized) }
    }

    /// Internal, not private, so `RedesignPermissionsFlowTests` can pin this directly (final
    /// review M-9): the seeded denied line must follow the seeded step exactly as
    /// `seededBridge` does below, not always show the Screen Time fixture line regardless of
    /// which step was seeded.
    static func initialDeniedLine(seed: Seed?) -> String? {
        #if DEBUG
        guard let seed, seed.denied else { return nil }
        switch seed.step {
        case .screenTime: return ScreenFixtures.permissionsDeniedLine
        case .notifications: return PermissionsSequence.deniedLine(for: .notifications)
        case .health: return PermissionsSequence.deniedLine(for: .health)
        case .done: return nil
        }
        #else
        return nil
        #endif
    }

    #if DEBUG
    /// The seeded bridge on a denied seed returns the prototype line so the seeded
    /// `permissionsDenied` shot equals the fixture shot; a real denial on device shows the
    /// settled line from `PermissionsSequence.deniedLine` (PR-2) — the one place the fixture
    /// and the real route differ by design.
    private static func seededBridge(_ seed: Seed) -> RedesignPermissionsBridge {
        .init(requestScreenTime: { seed.grants.0 ? .granted : .denied(line: ScreenFixtures.permissionsDeniedLine) },
              requestNotifications: { seed.grants.1 ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .notifications)) },
              requestHealth: { seed.grants.2 ? .granted : .denied(line: PermissionsSequence.deniedLine(for: .health)) })
    }
    #endif
}

#Preview {
    RedesignPermissionsFlow(onComplete: {}, focus: FocusAuthorizationService(), health: HealthKitService(), includesHealth: true)
}
