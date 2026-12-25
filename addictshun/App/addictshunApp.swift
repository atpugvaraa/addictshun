//
//  addictshunApp.swift
//  addictshun
//
//  Created by Aarav Gupta on 01/03/25.
//

import SwiftUI

@main
struct addictshunApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var dumpStore = DumpStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(dumpStore)
                .environment(AppRouter.shared)
        }
    }
}
