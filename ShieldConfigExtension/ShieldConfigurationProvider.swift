import ManagedSettings
import ManagedSettingsUI
import UIKit

class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    private static let quotes = [
        "Your attention is your most valuable asset.",
        "This moment has a price. Spend it where it counts.",
        "What you focus on is what you fund.",
        "Attention spent here costs more than you think.",
        "The present is an asset. Don\u{2019}t liquidate it.",
        "Every minute is a deposit \u{2014} choose the account.",
        "Your focus built everything you have. Protect it.",
    ]

    private var randomQuote: String {
        Self.quotes.randomElement() ?? Self.quotes[0]
    }

    private static let bgColor = UIColor(red: 0.12, green: 0.15, blue: 0.10, alpha: 1.0)
    private static let creamColor = UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1.0)
    private static let creamFaded = UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 0.7)
    private static let creamDim = UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 0.5)

    private func makeShieldConfiguration() -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: Self.bgColor,
            icon: nil,
            title: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: Self.creamColor
            ),
            subtitle: ShieldConfiguration.Label(
                text: randomQuote,
                color: Self.creamFaded
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: Self.bgColor
            ),
            primaryButtonBackgroundColor: Self.creamColor,
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Unlock Options",
                color: Self.creamDim
            )
        )
    }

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
