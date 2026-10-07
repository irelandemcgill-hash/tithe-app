#if DEBUG
import Foundation

/// Apple token revocation fix round (2026-09-30), plan `.planning/plans/2026-09-30-apple-token-revocation.md`
/// Task 3 Step 6. `-titheSeedSettingsDelete <node>` opens the Profile tab's Settings with the
/// deletion dialog (`deleteDialog`) or P-167 (`deleteAppleAlert`) already up, so both states can
/// be captured with no signed-in user and no tap. It writes nothing.
///
/// Reached by the same three bypasses `-titheSeedObligation` uses: the onboarding gate
/// (`OnboardingState`'s DEBUG overrides), the sign-in and paywall gates
/// (`TitheApp.debugSessionPhaseActive`) and the Screen Time gate (`FocusAuthorizationService`).
///
/// NEVER tap a button in either seeded state. With no signed-in user, "Delete Account" or
/// "Delete anyway" would still call the real `deleteAccount` callable.
enum SettingsSeed {
    static let nodes: [String] = ["deleteDialog", "deleteAppleAlert"]

    /// Pure parser: the node named after `-titheSeedSettingsDelete`, or nil when absent or
    /// unrecognized (`HomeSeed.node(arguments:)`'s "no crash on a bad seed" discipline).
    static func node(arguments: [String]) -> String? {
        guard let name = arguments.value(after: "-titheSeedSettingsDelete"), nodes.contains(name) else { return nil }
        return name
    }

    /// The dialog carries P-170 ("Apple will ask you to confirm it is you.") only for an Apple
    /// member, and a seeded launch has no member at all. True for every node, so the capture
    /// shows what an Apple member sees.
    static func forcesAppleMember(arguments: [String]) -> Bool {
        node(arguments: arguments) != nil
    }
}
#endif
