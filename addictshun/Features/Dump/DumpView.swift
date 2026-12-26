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
                // A form on the desk: the question, room to type, and boxes to tick.
                VStack(alignment: .leading, spacing: 12) {
                    Text(fromUrge ? "you were reaching for something. what is it?" : "what's in your head?")
                        .font(.signage(21, relativeTo: .title3))

                    TextEditor(text: $text)
                        .focused($editorFocused)
                        .scrollContentBackground(.hidden)
                        .font(.typed(17))
                        .tint(.redline)
                        .frame(height: 110)
                        .overlay(alignment: .topLeading) {
                            if text.isEmpty {
                                Text("Hindi, English, half sentences. Nobody reads this but you.")
                                    .font(.typed(17))
                                    .foregroundStyle(Color.crt.opacity(0.45))
                                    .padding(.top, 8)
                                    .padding(.horizontal, 5)
                                    .allowsHitTesting(false)
                            }
                        }

                    Divider().overlay(Color.walnut)

                    Text("what came right before?")
                        .font(.signage(17, relativeTo: .headline))

                    // One row, so it stays above the keyboard.
                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            ForEach(DumpTrigger.allCases) { option in
                                chip(option)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
                .foregroundStyle(Color.crt)
                .padding(16)
                .background(Color.paper, in: .rect(cornerRadius: 8))
                .frame(maxWidth: 500)
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom) {
                Button("file it") {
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
                .font(.typed(15, relativeTo: .subheadline))
                .foregroundStyle(selected ? Color.paper : .crt)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(selected ? Color.crt : .clear, in: .rect(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Color.walnut))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
