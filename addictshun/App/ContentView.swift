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
                VStack(spacing: 24) {
                    device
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
                ToolbarItem(placement: .principal) {
                    Text("addictshun")
                        .font(.signage(20, relativeTo: .headline))
                        .foregroundStyle(Color.paper)
                }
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

    @ViewBuilder
    private var device: some View {
        if blocks.state.blocked.isEmpty {
            TemPad(value: Text("0"), unit: "apps blocked")
        } else if let end = blocks.state.openUntil {
            TemPad(value: Text(timerInterval: Date.now...max(end, .now), countsDown: true), unit: "left, then it locks")
        } else if blocks.canStartPass {
            TemPad(value: Text("5:00"), unit: "minutes earned")
        } else if let steps = blocks.steps {
            TemPad(value: Text(BlockState.stepsPerPass - steps, format: .number), unit: "steps to go")
        } else {
            TemPad(value: Text(BlockState.stepsPerPass, format: .number), unit: "steps earn 5 minutes")
        }
    }

    private var status: some View {
        VStack(spacing: 8) {
            Group {
                if blocks.state.blocked.isEmpty {
                    Text("Pick the apps that pull you off your day.")
                } else if blocks.state.openUntil != nil {
                    Text("Everything blocks again on its own.")
                } else if blocks.canStartPass {
                    Text("It doesn't stack, so use it when you mean to.")
                } else if let steps = blocks.steps {
                    Text("\(steps) of \(BlockState.stepsPerPass) walked.")
                } else {
                    Text("Your apps are blocked until you walk.")
                }
            }
            .foregroundStyle(Color.paper.opacity(0.7))
            ForEach([blocks.openProblem, blocks.problem].compactMap { $0 }, id: \.self) { problem in
                Label(problem, systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(Color.redline)
            }
        }
        .multilineTextAlignment(.center)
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
