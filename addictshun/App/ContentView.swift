//
//  ContentView.swift
//  addictshun
//
//  Created by Aarav Gupta on 01/03/25.
//

import SwiftUI
import FamilyControls
import UserNotifications

struct ContentView: View {
    private let screenTimeService = ScreenTimeService()
    @State private var selectedActivities = AddictionReliefStore.load()
    @State private var showAppPicker = false

    @Environment(DumpStore.self) private var store
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        NavigationStack {
            List {
                Section {
                    Button {
                        router.openDump(fromUrge: false)
                    } label: {
                        Label("Dump it out", systemImage: "square.and.pencil")
                            .font(.headline)
                    }
                } footer: {
                    Text("Write whatever's in your head. One line counts.")
                }

                if let top = store.topTriggerThisWeek {
                    Section("This week") {
                        Text("Most common trigger: \(top.label)")
                    }
                }

                Section("Recent") {
                    if store.dumps.isEmpty {
                        Text("Nothing yet.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(store.dumps) { dump in
                        DumpRow(dump: dump)
                    }
                    .onDelete(perform: store.delete)
                }
            }
            .navigationTitle("addictshun")
            .toolbar {
                Button("Blocked apps") { showAppPicker = true }
            }
            .sheet(isPresented: $showAppPicker) {
                NavigationStack {
                    FamilyActivityPicker(selection: $selectedActivities)
                        .navigationTitle("Blocked apps")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            Button("Done") { showAppPicker = false }
                        }
                }
            }
            .sheet(isPresented: $router.showDump) {
                DumpView(fromUrge: router.dumpFromUrge)
            }
        }
        .task {
            do {
                try await screenTimeService.requestAuthorization()
            } catch {
                print(error.localizedDescription)
            }
            do {
                _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            } catch {
                print("Notification authorization failed: \(error.localizedDescription)")
            }
        }
        .onChange(of: selectedActivities) {
            screenTimeService.applyShield(to: selectedActivities)
            AddictionReliefStore.save(selectedActivities)
        }
    }
}

#Preview {
    ContentView()
        .environment(DumpStore())
        .environment(AppRouter.shared)
}
