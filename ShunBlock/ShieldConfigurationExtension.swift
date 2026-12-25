//
//  ShieldConfigurationExtension.swift
//  ShunBlock
//
//  Created by Aarav Gupta on 17/07/26.
//
//  Every shield has two buttons. Button handling lives in the ShunAction extension:
//  - primary ("close it") closes the shield and counts as one pull
//  - secondary ("write it down instead") posts a notification that opens the Dump screen
//

import ManagedSettings
import ManagedSettingsUI
import UIKit

// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        switch application.bundleIdentifier {
        case let id? where id.hasPrefix("com.burbn.instagram"):
            return shield(
                title: "caught the reflex",
                subtitle: "what were you doing right before this?"
            )
        case "com.atebits.Tweetie2":
            return shield(
                title: "autopilot again?",
                subtitle: "the feed will still be there after your next block"
            )
        case "com.linkedin.LinkedIn":
            return shield(
                title: "not right now",
                subtitle: "your path isn't on this feed. do your next small thing"
            )
        default:
            return defaultShield()
        }
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        defaultShield()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        defaultShield()
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        defaultShield()
    }

    private func defaultShield() -> ShieldConfiguration {
        shield(
            title: "you blocked this on purpose",
            subtitle: "close it, or write down what you wanted from it"
        )
    }

    private func shield(title: String, subtitle: String) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: .black,
            title: ShieldConfiguration.Label(text: title, color: .white),
            subtitle: ShieldConfiguration.Label(text: subtitle, color: .white),
            primaryButtonLabel: ShieldConfiguration.Label(text: "close it", color: .white),
            primaryButtonBackgroundColor: .systemBlue.withAlphaComponent(0.35),
            secondaryButtonLabel: ShieldConfiguration.Label(text: "write it down instead", color: .white)
        )
    }
}
