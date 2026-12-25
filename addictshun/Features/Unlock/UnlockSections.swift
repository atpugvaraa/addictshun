//
//  UnlockSections.swift
//  addictshun
//

import SwiftUI

struct UnlockSections: View {
    let model: BlockModel

    var body: some View {
        if !model.state.blocked.isEmpty {
            Section {
                if let end = model.state.openUntil {
                    LabeledContent("Open for") {
                        Text(timerInterval: Date.now...max(end, .now), countsDown: true)
                            .monospacedDigit()
                    }
                } else if model.canStartPass {
                    Button("Use your 5 minutes", systemImage: "lock.open") { model.startPass() }
                } else if let steps = model.steps {
                    ProgressView(value: Double(steps), total: Double(BlockState.stepsPerPass)) {
                        Text("\(steps) of \(BlockState.stepsPerPass) steps")
                    }
                }
                if let problem = model.problem {
                    Text(problem)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Walk to unlock")
            } footer: {
                Text("\(BlockState.stepsPerPass) steps gets you 5 minutes. They don't stack, and counting starts again when the 5 minutes end.")
            }
        }

        if !model.state.removals.isEmpty {
            Section {
                ForEach(model.state.removals) { removal in
                    HStack {
                        VStack(alignment: .leading) {
                            Text("^[\(removal.selection.count) block](inflect: true)")
                            Text(removal.readyAt, format: .dateTime.weekday().hour().minute())
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Keep blocked") { model.keepBlocked(removal.id) }
                            .buttonStyle(.bordered)
                    }
                }
            } header: {
                Text("Coming off")
            } footer: {
                Text("These stay blocked until then. Open addictshun after that to finish.")
            }
        }
    }
}
