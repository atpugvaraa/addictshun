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
                ForEach([model.openProblem, model.problem].compactMap { $0 }, id: \.self) { problem in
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
                    // Ticks so the row changes over when its 5 minutes start.
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let isOpen = removal.isOpen(at: context.date)
                        HStack {
                            VStack(alignment: .leading) {
                                Text("^[\(removal.selection.count) block](inflect: true)")
                                Group {
                                    if isOpen {
                                        Text("Open for \(Text(timerInterval: context.date...removal.endsAt, countsDown: true))")
                                            .monospacedDigit()
                                    } else {
                                        Text("Opens at \(removal.readyAt, format: .dateTime.hour().minute())")
                                    }
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button(isOpen ? "Block now" : "Keep blocked") { model.keepBlocked(removal.id) }
                                .buttonStyle(.bordered)
                        }
                    }
                }
            } header: {
                Text("Unticked")
            } footer: {
                Text("Each one opens at its time for 5 minutes, then blocks itself again.")
            }
        }
    }
}
