import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Supplies the full-screen message iOS shows whenever a blocked app
/// is launched. This runs in a separate extension process, entirely
/// outside the main app — it fires even if DoomBlock itself is closed
/// or has been swiped away, which is what makes the block permanent.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        Self.blockedConfiguration
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        Self.blockedConfiguration
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        Self.blockedConfiguration
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        Self.blockedConfiguration
    }

    private static var blockedConfiguration: ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemMaterialDark,
            backgroundColor: UIColor(red: 0.07, green: 0.07, blue: 0.10, alpha: 1.0),
            icon: UIImage(systemName: "hand.raised.fill"),
            title: ShieldConfiguration.Label(
                text: "This App Is Blocked",
                color: .white
            ),
            subtitle: ShieldConfiguration.Label(
                text: "You blocked this app in DoomBlock to protect your focus. Go do something that matters instead.",
                color: UIColor.white.withAlphaComponent(0.85)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Close",
                color: .white
            ),
            primaryButtonBackgroundColor: .systemRed
        )
    }
}
