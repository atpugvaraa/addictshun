//
//  AddictionReliefStore.swift
//  addictshun
//
//  Created by Aarav Gupta on 17/07/26.
//

import Foundation
import FamilyControls

/// Lives in the app group so ShunMonitor can put the shields back while the app is closed.
struct AddictionReliefStore {
    private static let appGroup = "group.aaravgupta.addictshun"
    private static let key = "blockState"
    private static let legacyKey = "selectedActivities"

    /// False if the app was signed without the app group. ShunMonitor couldn't relock then.
    static var isShared: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) != nil
    }

    static func load() -> BlockState? {
        do {
            if let data = UserDefaults(suiteName: appGroup)?.data(forKey: key) {
                return try JSONDecoder().decode(BlockState.self, from: data)
            }
            // Blocks saved before the app group existed.
            if let data = UserDefaults.standard.data(forKey: legacyKey) {
                return BlockState(blocked: try JSONDecoder().decode(FamilyActivitySelection.self, from: data))
            }
        } catch {
            print("Block state load failed: \(error.localizedDescription)")
        }
        return nil
    }

    static func save(_ state: BlockState) {
        do {
            UserDefaults(suiteName: appGroup)?.set(try JSONEncoder().encode(state), forKey: key)
        } catch {
            print("Block state save failed: \(error.localizedDescription)")
        }
    }
}
