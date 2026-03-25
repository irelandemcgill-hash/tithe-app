import Foundation
import ManagedSettings

// MARK: - ShieldActionExtension

/// Handles shield button taps for Gate 1 of the two-gate early exit flow.
///
/// - **Primary button ("Stay Focused"):** Dismisses the shield overlay. Shields remain active.
/// - **Secondary button ("Take My Tithe"):** Writes `earlyExitRequested = true` to App Group,
///   clears all shields via the named store, and dismisses. The main app detects the flag
///   on next foreground and presents Gate 2 (hold-to-confirm decision screen).
///
/// CRITICAL: This extension has a 5MB Jetsam limit. No heavy work — write the flag, clear the
/// store, and return immediately. Never trigger consequences or network calls from here.
///
/// Uses raw `UserDefaults(suiteName:)` — never `@AppStorage` (crashes in extension context).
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
            // "Stay Focused" — dismiss shield, keep blocking
            completionHandler(.close)

        case .secondaryButtonPressed:
            // Belt-and-suspenders guard: for fitness users, the secondary button should not
            // exist (ShieldConfigurationProvider returns nil secondaryButtonLabel), but if it
            // somehow fires, we must NOT write earlyExitRequested and NOT clear shields.
            let defaults = UserDefaults(suiteName: suiteName)
            let titheMMethod = defaults?.string(forKey: "tithe.session.titheMMethod") ?? ""
            if titheMMethod == "Your Wellbeing" {
                // Fitness session — no-op on secondary button press
                completionHandler(.none)
                return
            }

            // "Take My Tithe" — write early exit flag, remove shields
            // NOTE: suiteName must match AppGroup.suiteName in the main app target
            defaults?.set(true, forKey: "tithe.session.earlyExitRequested")
            defaults?.synchronize()  // Force flush — extension may be terminated immediately after completion handler
            ManagedSettingsStore(named: .titheSession).clearAllSettings()
            completionHandler(.close)

        @unknown default:
            completionHandler(.defer)
        }
    }
}
