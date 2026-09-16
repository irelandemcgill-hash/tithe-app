import ManagedSettings
import ManagedSettingsUI
import UIKit

// MARK: - ShieldConfigurationProvider
//
// APPROXIMATION of the Tithe Shield comp within ManagedSettingsUI limits (Task
// 12 of the core-loop rebuild, spec §4.9). `ShieldConfiguration` exposes only
// backgroundBlurStyle / backgroundColor / icon / title / subtitle /
// primaryButtonLabel(+backgroundColor) / secondaryButtonLabel — no custom
// SwiftUI view can be hosted here, unlike `ActiveSessionView` (the in-app
// equivalent of this screen, spec §4.4, which has the comp's full fidelity).
// Concrete deltas from the comp:
//   - No countdown dial, no live "time left" ticking figure — the comp's
//     center-stage element. `ShieldConfiguration` has no timer/countdown
//     knob; the ring and tabular-numeric clock cannot be approximated at all.
//   - No session name as a title element, no path/destination label
//     ("Redirecting to Future") — the extension has no App Group plumbing
//     for that data today, and adding it is a data-plumbing change, not a
//     restyle (out of scope for this task).
//   - No custom typography (Neue Haas Grotesk Display / Futura Cyrillic) —
//     `ShieldConfiguration.Label` renders system fonts only.
//   - No custom layout, spacing, or grain/texture overlay — the comp's
//     radial-gradient espresso backdrop and grain texture cannot be
//     approximated; only a flat `backgroundColor` + system blur are
//     available, so this uses the flat ground token instead.
//   - Only ONE secondary action slot exists (`secondaryButtonLabel`), and it
//     is left `nil` here (unchanged from before this task): the comp shows
//     a second "Unlock Options" text action, but this extension's
//     `ShieldActionExtension.handle(action:.secondaryButtonPressed:)` only
//     dismisses (identical to the primary action) — showing a button
//     labeled "Unlock Options" that does nothing but dismiss would mislabel
//     the actual behavior. Wiring the real early-exit hop from here is a
//     behavior change, not a restyle, and is explicitly out of scope (Task
//     12 brief: "keep the current action semantics unchanged").
//   - The fitness variant's progress figures (App Group–sourced) are the
//     one piece of genuinely live, per-member data this surface can show;
//     everything else is fixed copy from `ShieldCopy` (see that file for
//     why it's a separate shared-target file rather than `CopyBank`).
//     CORRECTED 2026-09-15 (fix plan A row A14, ruling A-7): "live" is now
//     enforced rather than assumed. The variant renders only for a session
//     the engine still reports as active, with figures that are actually
//     present — `ShieldCopy.subtitle` owns those guards.
class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    // MARK: - Brand Colors (UIKit — matches TitheDesignSystem hex values exactly)
    //
    // Espresso-dark ground token (spec §4.9/§5, `TitheDark.ground` = #1A1211,
    // superseding the pre-rebuild version's background hex) + the four-rung ink ladder
    // (`TitheDark.ink`/`ink80`/`ink70`/`ink62`, one base color at four
    // alphas) + the button pair (`TitheDark.blue`/`inkOnBlue`) that
    // `ActiveSessionView`'s own "Stay focused" button already uses (spec
    // §4.4). `TitheDesignSystem.swift` is SwiftUI `Color`-typed and app-
    // target-only, so — same posture the ORIGINAL version of this file
    // already established — these are hardcoded `UIColor` duplicates, not
    // an import.

    private static let ground     = UIColor(red: 0.102, green: 0.071, blue: 0.067, alpha: 1.0) // #1A1211
    private static let ink        = UIColor(red: 0.961, green: 0.945, blue: 0.918, alpha: 1.0) // #F5F1EA
    private static let ink70      = ink.withAlphaComponent(0.70) // tertiary/supporting text
    private static let blue       = UIColor(red: 0.659, green: 0.784, blue: 0.902, alpha: 1.0) // #A8C8E6
    private static let inkOnBlue  = UIColor(red: 0.118, green: 0.082, blue: 0.082, alpha: 1.0) // #1E1515

    // MARK: - App Group Reader

    private var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: "group.com.takeyourtithe.tithe")
    }

    // MARK: - Session State
    //
    // CORRECTED 2026-09-15 (fix plan A row A14, ruling A-7). The fitness variant
    // used to be decided by the METHOD key alone. `SessionService` writes that key
    // on session start and never clears it on session end, so after any wellbeing
    // session — and on every render inside a scheduled window with no session at
    // all — the shield still took the fitness branch and drew a live-looking
    // figure for a session that was over. The variant now also needs the engine's
    // own live flag, which the engine does clear.
    //
    // `AppGroup.swift` is compiled into this extension target (project.pbxproj,
    // the FFF20002 Sources phase), so these are the shared key constants, not
    // literals that could drift from the writer's spelling.

    /// Returns true if the session engine currently reports a live session.
    /// Absent reads false, which is the honest default: no flag, no session.
    private var isSessionActive: Bool {
        sharedDefaults?.bool(forKey: AppGroup.Keys.sessionIsActive) ?? false
    }

    // MARK: - Fitness Detection

    /// Returns true if the current/last session is a .wellbeing (fitness) session.
    /// On its own this says nothing about whether that session is still running —
    /// see `isSessionActive`.
    private var isFitness: Bool {
        let method = sharedDefaults?.string(forKey: AppGroup.Keys.titheMethod) ?? ""
        return method == "Your Wellbeing"
    }

    // MARK: - Fitness Progress Figures
    //
    // The one piece of genuinely live, per-member data this surface shows — the
    // wording around it, and the guards that decide whether it may be shown at
    // all, live in `ShieldCopy.subtitle` (pure, and covered by `ShieldCopyTests`;
    // this extension has no test host of its own).

    /// Read as an optional object, NOT `double(forKey:)`: that returns 0 for an
    /// absent key, which is how this surface composed "0 / 0 steps" for a member
    /// who had never been set a goal (row A14). Absent must stay distinguishable
    /// from a real zero.
    private func fitnessValue(_ key: String) -> Double? {
        sharedDefaults?.object(forKey: key) as? Double
    }

    /// The optional compound-goal metric (e.g. active minutes alongside steps),
    /// composed on the same terms as the primary: present keys, target above zero.
    /// `nil` for a single-goal session, and `nil` rather than "0 / 0 minutes" when
    /// the secondary type is set but its figures are not.
    private var secondaryProgressLine: String? {
        guard let secondaryType = sharedDefaults?.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType) else { return nil }
        return ShieldCopy.progressLine(
            progress: fitnessValue(AppGroup.Keys.fitnessGoalSecondaryCurrent),
            target: fitnessValue(AppGroup.Keys.fitnessGoalSecondaryTarget),
            unit: ShieldCopy.unitLabel(for: secondaryType)
        )
    }

    // MARK: - Factory

    private func makeShieldConfiguration() -> ShieldConfiguration {
        let subtitleText = ShieldCopy.subtitle(
            isActive: isSessionActive,
            isFitness: isFitness,
            progress: fitnessValue(AppGroup.Keys.fitnessGoalCurrent),
            target: fitnessValue(AppGroup.Keys.fitnessGoalTarget),
            unit: ShieldCopy.unitLabel(for: sharedDefaults?.string(forKey: AppGroup.Keys.fitnessGoalType)),
            secondary: secondaryProgressLine
        )

        // Shield is informational only — early exit is handled in the main app.
        // Both variants share the same title, colors, and primary action; only
        // the subtitle differs (spec §4.9). The title stays "In session" even
        // when the subtitle falls back to the standard line: no string exists for
        // the schedule-window case, and P-25 is proposed, not final (ruling R-P).
        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: Self.ground,
            icon: UIImage(named: "TitheLogo"),
            title: ShieldConfiguration.Label(text: ShieldCopy.title, color: Self.ink),
            subtitle: ShieldConfiguration.Label(text: subtitleText, color: Self.ink70),
            primaryButtonLabel: ShieldConfiguration.Label(text: ShieldCopy.primaryButtonLabel, color: Self.inkOnBlue),
            primaryButtonBackgroundColor: Self.blue,
            secondaryButtonLabel: nil
        )
    }

    // MARK: - Attempt Instrumentation (#96 — feeds Clarity's "trigger apps" card)

    /// Records one shield render for this application. The shield appearing IS
    /// the attempt signal — the member reached for a refused app mid-session.
    /// Jetsam-light: one small dict read-modify-write, capped at 50 apps.
    ///
    /// Honest caveat, by design: iOS may request a configuration more than
    /// once per visual presentation, so counts are an upper bound whose noise
    /// is roughly uniform across apps. The RANKING Clarity consumes is honest;
    /// the absolute number is never shown to the member.
    private func recordAttempt(for application: Application) {
        guard let token = application.token,
              let tokenData = try? JSONEncoder().encode(token),
              let defaults = sharedDefaults else { return }
        let key = tokenData.base64EncodedString()

        var counts = defaults.dictionary(forKey: "tithe.shield.attemptCounts") as? [String: Int] ?? [:]
        counts[key, default: 0] += 1

        // Bound storage: keep the 50 highest-count entries.
        if counts.count > 50 {
            let kept = counts.sorted { $0.value > $1.value }.prefix(50)
            counts = Dictionary(uniqueKeysWithValues: Array(kept))
        }
        defaults.set(counts, forKey: "tithe.shield.attemptCounts")

        // Display-name map (best effort — the name is nil in some contexts;
        // unnamed tokens are simply never surfaced by the app side).
        if let name = application.localizedDisplayName, !name.isEmpty {
            var names = defaults.dictionary(forKey: "tithe.shield.attemptNames") as? [String: String] ?? [:]
            if names[key] != name {
                names[key] = name
                defaults.set(names, forKey: "tithe.shield.attemptNames")
            }
        }
    }

    // MARK: - ShieldConfigurationDataSource overrides (all return branded config — FOCUS-06)

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        recordAttempt(for: application)
        return makeShieldConfiguration()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        recordAttempt(for: application)
        return makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }
}
