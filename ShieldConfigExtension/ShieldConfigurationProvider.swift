import ManagedSettings
import ManagedSettingsUI
import UIKit

class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    // MARK: - Brand Colors (UIKit — matches TitheDesignSystem hex values exactly)

    private static let courtGreen = UIColor(red: 0.106, green: 0.227, blue: 0.176, alpha: 1.0)  // #1B3A2D
    private static let cream      = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 1.0)  // #F5F0E8
    private static let creamFaded = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.75)
    private static let creamDim   = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.50)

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

    private var fitnessSubtitleText: String {
        let current = sharedDefaults?.double(forKey: "tithe.fitness.currentProgress") ?? 0
        let target = sharedDefaults?.double(forKey: "tithe.fitness.targetGoal") ?? 0
        let goalType = sharedDefaults?.string(forKey: "tithe.fitness.goalType") ?? "steps"

        let unitLabel: String
        switch goalType {
        case "activeCalories": unitLabel = "calories"
        case "exerciseMinutes": unitLabel = "minutes"
        default: unitLabel = "steps"
        }

        return "\(Int(current)) / \(Int(target)) \(unitLabel) toward your goal"
    }

    // MARK: - Factory

    private func makeShieldConfiguration() -> ShieldConfiguration {
        if isFitness {
            // Fitness-variant: progress text + close button.
            // Shield is informational only — early exit is handled in the main app.
            return ShieldConfiguration(
                backgroundBlurStyle: .systemUltraThinMaterialDark,
                backgroundColor: Self.courtGreen,
                icon: UIImage(named: "TitheLogo"),
                title: ShieldConfiguration.Label(text: "Keep Moving", color: Self.cream),
                subtitle: ShieldConfiguration.Label(text: fitnessSubtitleText, color: Self.creamFaded),
                primaryButtonLabel: ShieldConfiguration.Label(text: "Close", color: Self.courtGreen),
                primaryButtonBackgroundColor: Self.cream,
                secondaryButtonLabel: nil
            )
        }

        // Standard shield: branded quote + close button.
        // Shield is informational only — early exit is handled in the main app.
        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: Self.courtGreen,
            icon: UIImage(named: "TitheLogo"),
            title: ShieldConfiguration.Label(text: "Stay Focused", color: Self.cream),
            subtitle: ShieldConfiguration.Label(text: activeQuote, color: Self.creamFaded),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Close", color: Self.courtGreen),
            primaryButtonBackgroundColor: Self.cream,
            secondaryButtonLabel: nil
        )
    }

    // MARK: - ShieldConfigurationDataSource overrides (all return branded config — FOCUS-06)

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }
}
