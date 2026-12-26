//
//  NotesView.swift
//  addictshun
//

import SwiftUI

/// Everything written down so far, newest first, strung along the timeline.
struct NotesView: View {
    @Environment(DumpStore.self) private var store

    var body: some View {
        List {
            if let top = store.topTriggerThisWeek {
                Text("This week, \(top.label) pulled you most.")
                    .font(.title3.bold())
                    .foregroundStyle(Color.paper)
                    .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            ForEach(store.dumps) { dump in
                NoteRow(dump: dump)
                    .listRowInsets(EdgeInsets(top: 0, leading: 24, bottom: 0, trailing: 24))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .onDelete(perform: store.delete)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.umber)
        .overlay {
            if store.dumps.isEmpty {
                ContentUnavailableView(
                    "nothing written yet",
                    systemImage: "pencil.line",
                    description: Text("When something pulls at you, write one line. It shows up here.")
                )
                .foregroundStyle(Color.paper)
            }
        }
        .navigationTitle("your notes")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct NoteRow: View {
    let dump: Dump

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(dump.text)
                .foregroundStyle(Color.paper)
            Text(details)
                .font(.footnote)
                .foregroundStyle(Color.paper.opacity(0.55))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 24)
        .padding(.vertical, 12)
        .background(alignment: .topLeading) {
            ZStack(alignment: .top) {
                Rectangle()
                    .fill(Color.amber.opacity(0.35))
                    .frame(width: 2)
                Circle()
                    .fill(dump.cameFromUrge ? Color.redline : .amber)
                    .frame(width: 10, height: 10)
                    .padding(.top, 17)
            }
            .frame(width: 10)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var details: String {
        var parts = [dump.createdAt.formatted(.dateTime.day().month().hour().minute())]
        if let trigger = dump.trigger { parts.append("after \(trigger.label)") }
        if dump.cameFromUrge { parts.append("from a nudge") }
        return parts.joined(separator: ", ")
    }
}
