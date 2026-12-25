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

    func applyShield(to selection: FamilyActivitySelection) {
        store.shield.applications = selection.applicationTokens
        store.shield.webDomains = selection.webDomainTokens
        // Otherwise moving the clock forward would skip the waits.
        store.dateAndTime.requireAutomaticDateAndTime = selection.isEmpty ? nil : true
    }

    func liftShield() {
        store.shield.applications = nil
        store.shield.webDomains = nil
    }

    /// Asks the system to wake ShunMonitor when the pass ends. Schedules can't be shorter than
    /// 15 minutes, so the end warning marks the end of the pass and the real end is a backup.
    func scheduleRelock(now: Date = .now) throws {
        let length: TimeInterval = 15 * 60
        let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: Calendar.current.dateComponents(parts, from: now),
            intervalEnd: Calendar.current.dateComponents(parts, from: now + length),
            repeats: false,
            warningTime: DateComponents(second: Int(length - BlockState.passLength))
        )
        try DeviceActivityCenter().startMonitoring(DeviceActivityName("pass"), during: schedule)
    }
}
