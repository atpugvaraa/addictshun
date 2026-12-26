//
//  PendingRemovals.swift
//  addictshun
//

import SwiftUI

/// Unticked blocks: when each one opens, and a way to change your mind.
struct PendingRemovals: View {
    let model: BlockModel

    var body: some View {
        ForEach(model.state.removals) { removal in
            // Ticks so the row changes over when its 5 minutes start.
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let isOpen = removal.isOpen(at: context.date)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("^[\(removal.selection.count) unticked block](inflect: true)")
                            .foregroundStyle(Color.paper)
                        Group {
                            if isOpen {
                                Text("open for \(Text(timerInterval: context.date...removal.endsAt, countsDown: true))")
                                    .monospacedDigit()
                            } else {
                                Text("opens at \(removal.readyAt, format: .dateTime.hour().minute()), for 5 minutes")
                            }
                        }
                        .font(.footnote)
                        .foregroundStyle(Color.paper.opacity(0.65))
                    }
                    Spacer()
                    Button(isOpen ? "block now" : "keep blocked") { model.keepBlocked(removal.id) }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.amber)
                        .frame(minHeight: 44)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.crt, in: .rect(cornerRadius: 16))
            }
        }
    }
}
