//
//  Pulls.swift
//  addictshun
//

import Foundation

/// "prune this branch" presses from the last 30 minutes. ShunAction records them, ShunBlock draws them.
enum Pulls {
    private static let key = "pullTimestamps"
    private static let window: TimeInterval = 30 * 60
    private static var defaults: UserDefaults? { UserDefaults(suiteName: AddictionReliefStore.appGroup) }

    static func recent(at now: Date = .now) -> [Double] {
        (defaults?.array(forKey: key) as? [Double] ?? [])
            .filter { now.timeIntervalSince1970 - $0 < window }
    }

    /// Returns how many pulls are now in the window.
    static func record(at now: Date = .now) -> Int {
        let pulls = recent(at: now) + [now.timeIntervalSince1970]
        defaults?.set(pulls, forKey: key)
        return pulls.count
    }
}
