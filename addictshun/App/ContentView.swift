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
    @State private var blocks = BlockModel()
    @State private var pickerSelection = FamilyActivitySelection()
    @State private var showAppPicker = false

    @Environment(DumpStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.scenePhase) private var scenePhase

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

                UnlockSections(model: blocks)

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
                Button("Blocked apps") {
                    pickerSelection = blocks.state.wanted
                    showAppPicker = true
                }
            }
            .sheet(isPresented: $showAppPicker) {
                NavigationStack {
                    FamilyActivityPicker(selection: $pickerSelection)
                        .safeAreaInset(edge: .bottom) {
                            Text("New blocks start right away. Unticked ones open after 1 hour, for 5 minutes, then block again.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .padding()
                        }
                        .navigationTitle("Blocked apps")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { showAppPicker = false }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    blocks.edit(to: pickerSelection)
                                    showAppPicker = false
                                }
                            }
                        }
                }
            }
            .sheet(isPresented: $router.showDump) {
                DumpView(fromUrge: router.dumpFromUrge)
            }
        }
        .task {
            do {
                try await blocks.requestAuthorization()
            } catch {
                print(error.localizedDescription)
            }
            do {
                _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            } catch {
                print("Notification authorization failed: \(error.localizedDescription)")
            }
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            while !Task.isCancelled {
                await blocks.refresh()
                try? await Task.sleep(for: .seconds(3))
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(DumpStore())
        .environment(AppRouter.shared)
}
