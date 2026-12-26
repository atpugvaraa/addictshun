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
                VStack(alignment: .leading, spacing: 12) {
                    Text(fromUrge ? "you were reaching for something. what is it?" : "what's in your head?")
                        .font(.title3.bold())
                        .foregroundStyle(Color.paper)

                    TextEditor(text: $text)
                        .focused($editorFocused)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color.paper)
                        .frame(height: 110)
                        .padding(10)
                        .background(Color.crt, in: .rect(cornerRadius: 18))
                        .overlay(alignment: .topLeading) {
                            if text.isEmpty {
                                Text("Hindi, English, half sentences. Nobody reads this but you.")
                                    .foregroundStyle(Color.paper.opacity(0.4))
                                    .padding(.top, 18)
                                    .padding(.horizontal, 15)
                                    .allowsHitTesting(false)
                            }
                        }

                    Text("what came right before?")
                        .font(.headline)
                        .foregroundStyle(Color.paper)

                    // One row, so it stays above the keyboard.
                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            ForEach(DumpTrigger.allCases) { option in
                                chip(option)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                    .scrollClipDisabled()
                }
                .frame(maxWidth: 500)
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom) {
                Button("save note") {
                    store.add(Dump(
                        text: text.trimmingCharacters(in: .whitespacesAndNewlines),
                        trigger: trigger,
                        cameFromUrge: fromUrge
                    ))
                    dismiss()
                }
                .buttonStyle(ShieldButtonStyle())
                .disabled(!canSave)
                .frame(maxWidth: 500)
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Color.umber)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.umber)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { editorFocused = true }
        }
        .tint(.amber)
        .preferredColorScheme(.dark)
    }

    private func chip(_ option: DumpTrigger) -> some View {
        let selected = trigger == option
        return Button {
            trigger = selected ? nil : option
        } label: {
            Text(option.label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(selected ? Color.crt : .paper)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(selected ? Color.amber : .walnut, in: .capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
