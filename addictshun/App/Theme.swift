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
    static let shell = Color(uiColor: .shell)
}

extension Font {
    /// Office signage: headings and the readout.
    static func signage(_ size: CGFloat, relativeTo style: TextStyle = .title2) -> Font {
        .custom("Futura-Medium", size: size, relativeTo: style)
    }

    /// Paperwork: anything you wrote yourself, or a slip about it.
    static func typed(_ size: CGFloat, relativeTo style: TextStyle = .body) -> Font {
        .custom("AmericanTypewriter", size: size, relativeTo: style)
    }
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
