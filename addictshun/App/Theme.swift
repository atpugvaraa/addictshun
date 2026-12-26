//
//  Theme.swift
//  addictshun
//

import SwiftUI

extension Color {
    static let umber = Color(uiColor: .umber)
    static let crt = Color(uiColor: .crt)
    static let walnut = Color(uiColor: .walnut)
    static let amber = Color(uiColor: .amber)
    static let paper = Color(uiColor: .paper)
    static let redline = Color(uiColor: .redline)
    static let moss = Color(uiColor: .moss)
}

/// The shield's two buttons: a filled one for the main thing, a quiet one for the other.
struct ShieldButtonStyle: ButtonStyle {
    var filled = true

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(filled ? Color.crt : .amber)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(filled ? Color.amber : .clear, in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? 1 : 0.35)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}
