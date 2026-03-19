import ManagedSettings
import ManagedSettingsUI
import UIKit

class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.12, green: 0.15, blue: 0.10, alpha: 1.0),
            icon: nil,
            title: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1.0)
            ),
            subtitle: ShieldConfiguration.Label(
                text: "Your attention is your most valuable asset.",
                color: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 0.7)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: UIColor(red: 0.12, green: 0.15, blue: 0.10, alpha: 1.0)
            ),
            primaryButtonBackgroundColor: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1.0),
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Unlock Options",
                color: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 0.5)
            )
        )
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        configuration(shielding: application)
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.12, green: 0.15, blue: 0.10, alpha: 1.0),
            title: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1.0)
            ),
            subtitle: ShieldConfiguration.Label(
                text: "Your attention is your most valuable asset.",
                color: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 0.7)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: UIColor(red: 0.12, green: 0.15, blue: 0.10, alpha: 1.0)
            ),
            primaryButtonBackgroundColor: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1.0),
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Unlock Options",
                color: UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 0.5)
            )
        )
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        configuration(shielding: webDomain)
    }
}
