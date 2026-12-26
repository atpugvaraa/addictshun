//
//  NotesView.swift
//  addictshun
//

import SwiftUI

/// Everything written down so far, newest first, one slip each.
struct NotesView: View {
    @Environment(DumpStore.self) private var store

    var body: some View {
        List {
            if let top = store.topTriggerThisWeek {
                Text("This week, \(top.label) pulled you most.")
                    .font(.signage(21, relativeTo: .title3))
                    .foregroundStyle(Color.paper)
                    .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            ForEach(store.dumps) { dump in
                NoteRow(dump: dump)
                    .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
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
        VStack(alignment: .leading, spacing: 8) {
            Text(dump.text)
                .font(.typed(17))
            HStack(alignment: .firstTextBaseline) {
                Text(details)
                    .font(.typed(13, relativeTo: .footnote))
                    .opacity(0.65)
                Spacer()
                if dump.cameFromUrge {
                    Text("nudged")
                        .font(.signage(13, relativeTo: .footnote))
                        .foregroundStyle(Color.redline)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color.redline, lineWidth: 1.5))
                        .rotationEffect(.degrees(-4))
                }
            }
        }
        .foregroundStyle(Color.crt)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.paper, in: .rect(cornerRadius: 6))
        .accessibilityElement(children: .combine)
    }

    private var details: String {
        var parts = [dump.createdAt.formatted(.dateTime.day().month().hour().minute())]
        if let trigger = dump.trigger { parts.append("after \(trigger.label)") }
        return parts.joined(separator: ", ")
    }
}
