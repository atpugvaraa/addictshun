//
//  ShieldActionExtension.swift
//  ShunAction
//
//  Handles the two shield buttons configured in ShunBlock:
//  - primary ("prune this branch"): counts a pull; 3 pulls in 30 min nudges you to write it down
//  - secondary ("write it down instead"): posts a notification that opens the Dump screen
//

import ManagedSettings
import UserNotifications

// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class ShieldActionExtension: ShieldActionDelegate {
    private static let pullsKey = "pullTimestamps"
    private static let lastNudgeKey = "lastNudgeAt"
    private static let pullWindow: TimeInterval = 30 * 60
    private static let nudgeCooldown: TimeInterval = 20 * 60
    private static let pullsBeforeNudge = 3

    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        handle(action, completionHandler: completionHandler)
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        handle(action, completionHandler: completionHandler)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        handle(action, completionHandler: completionHandler)
    }

    private func handle(_ action: ShieldAction, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            recordPull(completionHandler: completionHandler)
        case .secondaryButtonPressed:
            postDumpNotification(
                title: "Write it down",
                body: "Tap to dump what's in your head."
            ) { _ in completionHandler(.close) }
        default:
            // Secondary submenu items (newer SDKs) aren't configured on our shields.
            completionHandler(.close)
        }
    }

    private func recordPull(completionHandler: @escaping (ShieldActionResponse) -> Void) {
        let defaults = UserDefaults.standard
        let now = Date().timeIntervalSince1970

        var pulls = (defaults.array(forKey: Self.pullsKey) as? [Double] ?? [])
            .filter { now - $0 < Self.pullWindow }
        pulls.append(now)
        defaults.set(pulls, forKey: Self.pullsKey)

        let lastNudge = defaults.double(forKey: Self.lastNudgeKey) // 0 when never nudged
        guard pulls.count >= Self.pullsBeforeNudge, now - lastNudge > Self.nudgeCooldown else {
            completionHandler(.close)
            return
        }

        postDumpNotification(
            title: "That's 3 pulls in 30 min",
            body: "Something's pulling at you. Tap and write it down, one line is enough."
        ) { error in
            // Only start the cooldown if the nudge actually got scheduled.
            if error == nil {
                defaults.set(now, forKey: Self.lastNudgeKey)
            }
            completionHandler(.close)
        }
    }

    private func postDumpNotification(title: String, body: String, completion: @escaping (Error?) -> Void) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = ["route": "dump"]

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("ShunAction notification failed: \(error.localizedDescription)")
            }
            completion(error)
        }
    }
}
