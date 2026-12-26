//
//  HoldButton.swift
//  addictshun
//

import SwiftUI

/// Opening the apps takes a second of holding, so it can't happen on reflex.
struct HoldButton: View {
    let title: String
    let action: () -> Void

    private let duration = 1.2
    @State private var holding = false

    var body: some View {
        label(.amber)
            .overlay {
                label(.crt)
                    .background(Color.amber)
                    .mask(alignment: .leading) {
                        Rectangle().scaleEffect(x: holding ? 1 : 0, anchor: .leading)
                    }
            }
            .clipShape(.capsule)
            .overlay(Capsule().strokeBorder(Color.amber, lineWidth: 2))
            .contentShape(.capsule)
            .scaleEffect(holding ? 0.97 : 1)
            .onLongPressGesture(minimumDuration: duration) {
                action()
            } onPressingChanged: { pressing in
                // Slow while you're deciding, quick when you let go.
                withAnimation(pressing ? .linear(duration: duration) : .easeOut(duration: 0.2)) {
                    holding = pressing
                }
            }
            .sensoryFeedback(.impact, trigger: holding) { _, now in now }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { action() }
    }

    private func label(_ color: Color) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 54)
    }
}
