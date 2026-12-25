//
//  ScreenTimeService.swift
//  addictshun
//
//  Created by Aarav Gupta on 17/07/26.
//

import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings

//@Observable
class ScreenTimeService {
    private let store = ManagedSettingsStore()

    func requestAuthorization() async throws {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    }

    func applyShield(for state: BlockState, at now: Date = .now) {
        let shielded = state.shielded(at: now)
        store.shield.applications = shielded.applicationTokens
        store.shield.webDomains = shielded.webDomainTokens
        // Otherwise moving the clock forward would skip the waits.
        store.dateAndTime.requireAutomaticDateAndTime = state.blocked.isEmpty ? nil : true
    }

    /// Asks the system to wake ShunMonitor when the pass ends.
    func scheduleRelock(now: Date = .now) throws {
        try schedule(DeviceActivityName("pass"), opening: now)
    }

    /// Asks the system to wake ShunMonitor when each unticked block opens and closes.
    func scheduleRemovals(_ removals: [BlockState.Removal]) throws {
        let center = DeviceActivityCenter()
        let prefix = "untick-"
        let names = removals.map { DeviceActivityName(prefix + $0.id.uuidString) }
        let running = center.activities
        center.stopMonitoring(running.filter { $0.rawValue.hasPrefix(prefix) && !names.contains($0) })
        for (name, removal) in zip(names, removals) where !running.contains(name) {
            try schedule(name, opening: removal.readyAt)
        }
    }

    /// Schedules can't be shorter than 15 minutes, so the end warning marks the end of the
    /// 5 minutes and the real end is a backup.
    private func schedule(_ name: DeviceActivityName, opening start: Date) throws {
        let length: TimeInterval = 15 * 60
        let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: Calendar.current.dateComponents(parts, from: start),
            intervalEnd: Calendar.current.dateComponents(parts, from: start + length),
            repeats: false,
            warningTime: DateComponents(second: Int(length - BlockState.passLength))
        )
        try DeviceActivityCenter().startMonitoring(name, during: schedule)
    }
}
