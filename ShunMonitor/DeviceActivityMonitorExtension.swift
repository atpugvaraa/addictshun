//
//  DeviceActivityMonitorExtension.swift
//  ShunMonitor
//
//  Opens and closes blocks on time, even if addictshun is closed.
//

import DeviceActivity
import Foundation

// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        update()
    }

    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        update()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        update()
    }

    private func update() {
        guard let state = AddictionReliefStore.load() else { return }
        // Schedules drop fractions of a second, so these can arrive just before the saved time.
        ScreenTimeService().applyShield(for: state, at: .now + 2)
    }
}
