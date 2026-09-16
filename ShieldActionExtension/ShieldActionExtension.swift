import Foundation
import ManagedSettings

// MARK: - ShieldActionExtension

/// Handles shield button taps. Every action this extension takes is a dismissal.
///
/// CORRECTED 2026-09-15 (fix plan A row A15). This block described a two-gate early exit that
/// begins here: a secondary button labelled "Take My Tithe" writing `earlyExitRequested` to the
/// App Group, clearing the shields through the named store, and the app picking the flag up on
/// next foreground. That code was real once — it was deleted on 2026-04-22 by 3740648 ("early
/// exit overhaul"), which took out both the `set(true, forKey: "tithe.session.earlyExitRequested")`
/// and the `ManagedSettingsStore(named: .titheSession).clearAllSettings()` and left the comment
/// standing for five months. There is no button to press for it either:
/// `ShieldConfigurationProvider` ships `secondaryButtonLabel: nil` deliberately (see its
/// APPROXIMATION note), precisely because both arms here behave identically and a button
/// labelled "Unlock Options" that only dismisses would mislabel what happens. Early exit is
/// entered in the app, from `ActiveSessionView`. `ShieldCopyTests` holds this file to what these
/// comments now claim.
///
/// - **Primary button ("Stay focused" — `ShieldCopy.primaryButtonLabel`):** dismisses the shield
///   overlay. Shields remain active.
/// - **Secondary button:** not shipped. The arm returns the same dismissal if the OS ever
///   delivers one.
///
/// CRITICAL: This extension has a 5MB Jetsam limit. No heavy work — return immediately. Never
/// trigger consequences, write shared state, or make network calls from here.
///
/// If shared state is ever needed here, note that `AppGroup.swift` is NOT compiled into this
/// target (project.pbxproj: this target's Sources phase carries only this file and
/// `ManagedSettingsStore+Tithe.swift`), so `suiteName` below is a hand-kept MIRROR of
/// `AppGroup.suiteName`, and any key would have to mirror `AppGroup.Keys` the same way (N-7).
/// Raw `UserDefaults(suiteName:)` only — never `@AppStorage` (crashes in extension context).
class TitheShieldActionExtension: ShieldActionDelegate {

    // MARK: - Constants

    private let suiteName = "group.com.takeyourtithe.tithe"

    // MARK: - Application-Level Shield Actions

    override func handle(
        action: ShieldAction,
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        handleAction(action, completionHandler: completionHandler)
    }

    // MARK: - Web Domain Shield Actions

    override func handle(
        action: ShieldAction,
        for webDomain: WebDomainToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        handleAction(action, completionHandler: completionHandler)
    }

    // MARK: - Category-Level Shield Actions

    override func handle(
        action: ShieldAction,
        for category: ActivityCategoryToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        handleAction(action, completionHandler: completionHandler)
    }

    // MARK: - Shared Logic

    private func handleAction(
        _ action: ShieldAction,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            // CORRECTED 2026-09-15 (fix plan A row A15): the button is labelled "Stay focused"
            // (`ShieldCopy.primaryButtonLabel`), not "Close". `.close` is the RESPONSE — dismiss
            // the shield overlay, keep blocking active. The shield is informational only; early
            // exit is entered in the main app's ActiveSessionView.
            completionHandler(.close)

        case .secondaryButtonPressed:
            // Unreachable from the shipped shield: `ShieldConfigurationProvider` sends
            // `secondaryButtonLabel: nil`, so the OS draws no second action. Handled anyway, and
            // identically, so a future label cannot ship a silently different behaviour by
            // accident — it would have to be written here first.
            completionHandler(.close)

        @unknown default:
            completionHandler(.defer)
        }
    }
}
