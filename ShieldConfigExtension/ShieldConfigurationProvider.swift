import ManagedSettings
import ManagedSettingsUI
import UIKit

class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    // MARK: - Brand Colors (UIKit — matches TitheDesignSystem hex values exactly)

    private static let courtGreen = UIColor(red: 0.106, green: 0.227, blue: 0.176, alpha: 1.0)  // #1B3A2D
    private static let cream      = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 1.0)  // #F5F0E8
    private static let creamFaded = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.75)
    private static let creamDim   = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.50)

    // MARK: - Quote (read from App Group — main app writes on session start)

    private var activeQuote: String {
        let fallback = "Your attention is your most valuable asset."
        return UserDefaults(suiteName: "group.com.takeyourtithe.tithe")?
            .string(forKey: "tithe.shield.quote") ?? fallback
    }

    // MARK: - Factory

    private func makeShieldConfiguration() -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: Self.courtGreen,
            icon: UIImage(named: "TitheLogo"),
            title: ShieldConfiguration.Label(text: "Stay Focused", color: Self.cream),
            subtitle: ShieldConfiguration.Label(text: activeQuote, color: Self.creamFaded),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Stay Focused", color: Self.courtGreen),
            primaryButtonBackgroundColor: Self.cream,
            secondaryButtonLabel: ShieldConfiguration.Label(text: "Take My Tithe", color: Self.creamDim)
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
