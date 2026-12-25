//
//  ShieldConfigurationExtension.swift
//  ShunBlock
//
//  Created by Aarav Gupta on 17/07/26.
//
//  Every shield has two buttons. Button handling lives in the ShunAction extension:
//  - primary ("prune this branch") closes the shield and counts as one pull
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
                subtitle: "the feed will still be there after your next block",
                reach: 0.6
            )
        case "com.linkedin.LinkedIn":
            return shield(
                title: "not right now",
                subtitle: "your path isn't on this feed. do your next small thing",
                reach: 1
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
            title: "you branched off",
            subtitle: "what were you doing right before this?"
        )
    }

    private func shield(title: String, subtitle: String, reach: CGFloat = 0.25) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundColor: .umber,
            icon: TimelineEmblem.image(reach: reach),
            title: ShieldConfiguration.Label(text: title, color: .paper),
            subtitle: ShieldConfiguration.Label(text: subtitle, color: .paper.withAlphaComponent(0.72)),
            primaryButtonLabel: ShieldConfiguration.Label(text: "prune this branch", color: .crt),
            primaryButtonBackgroundColor: .amber,
            secondaryButtonLabel: ShieldConfiguration.Label(text: "write it down instead", color: .amber)
        )
    }
}
