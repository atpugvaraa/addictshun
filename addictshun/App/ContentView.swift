//
//  ContentView.swift
//  addictshun
//
//  Created by Aarav Gupta on 01/03/25.
//
//  Home has one job: say where you stand and offer the next thing to do.
//  What you can act on sits at the bottom, settings at the top.
//

import SwiftUI
import FamilyControls
import UserNotifications

struct ContentView: View {
    @State private var blocks = BlockModel()
    @State private var pickerSelection = FamilyActivitySelection()
    @State private var showAppPicker = false

    @Environment(AppRouter.self) private var router
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var router = router

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    TimelineMonitor(progress: progress)
                    status
                    PendingRemovals(model: blocks)
                }
                .frame(maxWidth: 500)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) { actions }
            .background(Color.umber)
            .navigationTitle("addictshun")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        NotesView()
                    } label: {
                        Label("Your notes", systemImage: "book.closed")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Blocked apps", systemImage: "shield") { pickApps() }
                }
            }
            .sheet(isPresented: $showAppPicker) { appPicker }
            .sheet(isPresented: $router.showDump) {
                DumpView(fromUrge: router.dumpFromUrge)
            }
        }
        .tint(.amber)
        .preferredColorScheme(.dark)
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

    private var progress: Double {
        if blocks.state.blocked.isEmpty { return 0 }
        if blocks.state.openUntil != nil { return 1 }
        return Double(blocks.steps ?? 0) / Double(BlockState.stepsPerPass)
    }

    private var status: some View {
        VStack(alignment: .leading, spacing: 8) {
            if blocks.state.blocked.isEmpty {
                headline("nothing is blocked yet")
                detail("Pick the apps that pull you off your day.")
            } else if let end = blocks.state.openUntil {
                headline("open for \(Text(timerInterval: Date.now...max(end, .now), countsDown: true))")
                detail("Everything blocks itself again when this ends.")
            } else if blocks.canStartPass {
                headline("you walked it")
                detail("5 minutes are yours. They don't stack, so use them when you mean to.")
            } else if let steps = blocks.steps {
                headline("\(BlockState.stepsPerPass - steps) steps to go")
                detail("\(steps) of \(BlockState.stepsPerPass) walked. That earns 5 minutes.")
            } else {
                headline("your apps are blocked")
                detail("Walk \(BlockState.stepsPerPass) steps to earn 5 minutes.")
            }
            ForEach([blocks.openProblem, blocks.problem].compactMap { $0 }, id: \.self) { problem in
                Label(problem, systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(Color.redline)
            }
        }
    }

    private func headline(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.largeTitle.bold())
            .monospacedDigit()
            .foregroundStyle(Color.paper)
            .contentTransition(.numericText(countsDown: true))
    }

    private func detail(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .foregroundStyle(Color.paper.opacity(0.65))
    }

    private var actions: some View {
        VStack(spacing: 4) {
            if blocks.state.blocked.isEmpty {
                Button("choose apps to block") { pickApps() }
                    .buttonStyle(ShieldButtonStyle())
                Button("write something down") { router.openDump(fromUrge: false) }
                    .buttonStyle(ShieldButtonStyle(filled: false))
            } else if blocks.canStartPass {
                HoldButton(title: "hold to open for 5 minutes") { blocks.startPass() }
                Button("write it down instead") { router.openDump(fromUrge: false) }
                    .buttonStyle(ShieldButtonStyle(filled: false))
            } else {
                Button("write it down") { router.openDump(fromUrge: false) }
                    .buttonStyle(ShieldButtonStyle())
            }
        }
        .frame(maxWidth: 500)
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Color.umber)
    }

    private func pickApps() {
        pickerSelection = blocks.state.wanted
        showAppPicker = true
    }

    private var appPicker: some View {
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
}

#Preview {
    ContentView()
        .environment(DumpStore())
        .environment(AppRouter.shared)
}
