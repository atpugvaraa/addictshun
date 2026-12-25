//
//  DumpView.swift
//  addictshun
//

import SwiftUI

struct DumpView: View {
    let fromUrge: Bool

    @Environment(DumpStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var trigger: DumpTrigger?
    @FocusState private var editorFocused: Bool

    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if fromUrge {
                        Text("You were reaching for an app. Get what's in your head out first.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    TextEditor(text: $text)
                        .focused($editorFocused)
                        .frame(minHeight: 200)
                        .padding(8)
                        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 12))
                        .overlay(alignment: .topLeading) {
                            if text.isEmpty {
                                Text("Hindi, English, half sentences. Nobody reads this but you.")
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 16)
                                    .padding(.leading, 13)
                                    .allowsHitTesting(false)
                            }
                        }

                    Text("What came right before?")
                        .font(.subheadline.weight(.semibold))

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], alignment: .leading, spacing: 8) {
                        ForEach(DumpTrigger.allCases) { option in
                            Button(option.label) {
                                trigger = (trigger == option) ? nil : option
                            }
                            .buttonStyle(.bordered)
                            .tint(trigger == option ? .accentColor : .secondary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Dump it out")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.add(Dump(
                            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
                            trigger: trigger,
                            cameFromUrge: fromUrge
                        ))
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
            .onAppear { editorFocused = true }
        }
    }
}

struct DumpRow: View {
    let dump: Dump

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(dump.text)
                .lineLimit(3)
            HStack(spacing: 6) {
                Text(dump.createdAt, format: .dateTime.day().month().hour().minute())
                if let trigger = dump.trigger {
                    Text("· \(trigger.label)")
                }
                if dump.cameFromUrge {
                    Text("· from a nudge")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}
