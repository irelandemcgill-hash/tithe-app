import ManagedSettings
import ManagedSettingsUI
import UIKit

class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    // MARK: - Brand Colors (UIKit — matches TitheDesignSystem hex values exactly)

    private static let espressoDeep = UIColor(red: 0.118, green: 0.102, blue: 0.090, alpha: 1.0) // #1E1A17
    private static let cream        = UIColor(red: 0.980, green: 0.965, blue: 0.933, alpha: 1.0) // #FAF6EE
    private static let creamFaded   = UIColor(red: 0.980, green: 0.965, blue: 0.933, alpha: 0.75)
    private static let creamDim     = UIColor(red: 0.980, green: 0.965, blue: 0.933, alpha: 0.50)

    // MARK: - App Group Reader

    private var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: "group.com.takeyourtithe.tithe")
    }

    // MARK: - Quote (read from App Group — main app writes on session start)

    private var activeQuote: String {
        let fallback = "Your attention is your most valuable asset."
        return sharedDefaults?.string(forKey: "tithe.shield.quote") ?? fallback
    }

    // MARK: - Fitness Detection

    /// Returns true if the current session is a .wellbeing (fitness) session.
    private var isFitness: Bool {
        let method = sharedDefaults?.string(forKey: "tithe.session.titheMMethod") ?? ""
        return method == "Your Wellbeing"
    }

    // MARK: - Fitness Progress Text

    private func unitLabel(for goalType: String?) -> String {
        switch goalType {
        case "activeCalories": return "calories"
        case "exerciseMinutes": return "minutes"
        case "specificWorkout": return "workouts"
        default: return "steps"
        }
    }

    private var fitnessSubtitleText: String {
        let current = sharedDefaults?.double(forKey: "tithe.fitness.currentProgress") ?? 0
        let target = sharedDefaults?.double(forKey: "tithe.fitness.targetGoal") ?? 0
        let primary = "\(Int(current)) / \(Int(target)) \(unitLabel(for: sharedDefaults?.string(forKey: "tithe.fitness.goalType")))"

        // Compound goal — append the optional secondary metric (e.g. active minutes)
        // so the shield shows both targets the user must clear.
        if let secondaryType = sharedDefaults?.string(forKey: "tithe.fitness.secondaryGoalType") {
            let secondaryCurrent = sharedDefaults?.double(forKey: "tithe.fitness.secondaryCurrentProgress") ?? 0
            let secondaryTarget = sharedDefaults?.double(forKey: "tithe.fitness.secondaryTargetGoal") ?? 0
            return "\(primary) and \(Int(secondaryCurrent)) / \(Int(secondaryTarget)) \(unitLabel(for: secondaryType))"
        }

        return "\(primary) toward your goal"
    }

    // MARK: - Factory

    private func makeShieldConfiguration() -> ShieldConfiguration {
        if isFitness {
            // Fitness-variant: progress text + close button.
            // Shield is informational only — early exit is handled in the main app.
            return ShieldConfiguration(
                backgroundBlurStyle: .systemUltraThinMaterialDark,
                backgroundColor: Self.espressoDeep,
                icon: UIImage(named: "TitheLogo"),
                title: ShieldConfiguration.Label(text: "Keep Moving", color: Self.cream),
                subtitle: ShieldConfiguration.Label(text: fitnessSubtitleText, color: Self.creamFaded),
                primaryButtonLabel: ShieldConfiguration.Label(text: "Close", color: Self.espressoDeep),
                primaryButtonBackgroundColor: Self.cream,
                secondaryButtonLabel: nil
            )
        }

        // Standard shield: branded quote + close button.
        // Shield is informational only — early exit is handled in the main app.
        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: Self.espressoDeep,
            icon: UIImage(named: "TitheLogo"),
            title: ShieldConfiguration.Label(text: "Stay Focused", color: Self.cream),
            subtitle: ShieldConfiguration.Label(text: activeQuote, color: Self.creamFaded),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Close", color: Self.espressoDeep),
            primaryButtonBackgroundColor: Self.cream,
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
