//
//  NotificationRouting.swift
//  addictshun
//
//  The ShunAction shield extension posts a local notification with
//  userInfo["route"] == "dump". Tapping it opens the app straight into DumpView.
//

import SwiftUI
import UserNotifications

@Observable
final class AppRouter {
    static let shared = AppRouter()

    var showDump = false
    var dumpFromUrge = false

    func openDump(fromUrge: Bool) {
        dumpFromUrge = fromUrge
        showDump = true
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        if response.notification.request.content.userInfo["route"] as? String == "dump" {
            DispatchQueue.main.async {
                AppRouter.shared.openDump(fromUrge: true)
            }
        }
        completionHandler()
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
