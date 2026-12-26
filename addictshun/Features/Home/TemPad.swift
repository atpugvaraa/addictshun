//
//  TemPad.swift
//  addictshun
//

import SwiftUI

/// A chunky handheld readout from a 70s office that keeps time: one number, and what it means.
struct TemPad: View {
    let value: Text
    let unit: String

    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 2) {
                value
                    .font(.signage(88, relativeTo: .largeTitle))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText(countsDown: true))
                Text(unit)
                    .font(.signage(19, relativeTo: .title3))
                    .opacity(0.75)
            }
            .foregroundStyle(Color.amber)
            .frame(maxWidth: .infinity, minHeight: 210)
            .padding(.horizontal, 16)
            .background {
                Color.crt.overlay(Scanlines().stroke(Color.amber.opacity(0.05), lineWidth: 1))
            }
            .clipShape(.rect(cornerRadius: 26))
            .overlay(RoundedRectangle(cornerRadius: 26).strokeBorder(Color.walnut, lineWidth: 6))

            // Speaker slots and two keys.
            HStack(spacing: 6) {
                ForEach(0..<5, id: \.self) { _ in
                    Capsule().frame(width: 4, height: 20)
                }
                Spacer()
                Circle().frame(width: 20, height: 20)
                Circle().frame(width: 20, height: 20)
            }
            .foregroundStyle(Color.walnut)
            .padding(.horizontal, 8)
            .accessibilityHidden(true)
        }
        .padding(14)
        .background(Color.shell, in: .rect(cornerRadius: 40))
        .accessibilityElement(children: .combine)
    }
}

private struct Scanlines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for y in stride(from: CGFloat(2), to: rect.height, by: 4) {
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: rect.width, y: y))
        }
        return path
    }
}
