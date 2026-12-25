//
//  DeviceActivityMonitorExtension.swift
//  ShunMonitor
//
//  Puts the shields back when a 5 minute pass ends, even if addictshun is closed.
//

import DeviceActivity
import Foundation

// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        relock()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // Starting a new pass replaces the old schedule, which can end it late. Leave the new pass alone.
        if let end = AddictionReliefStore.load()?.openUntil, end > .now { return }
        relock()
    }

    private func relock() {
        guard let state = AddictionReliefStore.load() else { return }
        ScreenTimeService().applyShield(to: state.blocked)
    }
}
