//
//  TimelineMonitor.swift
//  addictshun
//

import SwiftUI

/// The shield's little screen, full size: your timeline, and a branch that grows as you walk.
struct TimelineMonitor: View {
    /// 0...1 of the way to the next pass. At 1 the branch is past the line.
    let progress: Double

    @State private var shown: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color.crt
            Graticule().stroke(Color.amber.opacity(0.08), lineWidth: 1)
            TargetLine().stroke(Color.moss, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [8, 7]))
            ForEach(0..<4, id: \.self) { strand in
                Strand(index: strand)
                    .stroke(Color.amber.opacity(strand == 0 ? 0.8 : 0.3), lineWidth: strand == 0 ? 2.5 : 1)
            }
            if shown > 0 {
                Branch(progress: shown)
                    .stroke(Color.moss, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                BranchTip(progress: shown).fill(Color.crt)
                BranchTip(progress: shown).stroke(Color.moss, lineWidth: 3)
            }
            Fork().fill(Color.paper)
        }
        .clipShape(.rect(cornerRadius: 22))
        .padding(8)
        .background(Color.walnut, in: .rect(cornerRadius: 30))
        .aspectRatio(1.3, contentMode: .fit)
        .accessibilityHidden(true)
        .onAppear { grow() }
        .onChange(of: progress) { grow() }
    }

    private func grow() {
        let target = min(max(progress, 0), 1)
        withAnimation(reduceMotion ? nil : .timingCurve(0.77, 0, 0.175, 1, duration: 0.7)) {
            shown = target
        }
    }
}

// Positions are fractions of the screen, y going down.
private let forkPoint = CGPoint(x: 0.2, y: 0.76)

private func point(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> CGPoint {
    CGPoint(x: rect.width * x, y: rect.height * y)
}

private func tipPoint(_ progress: Double, in rect: CGRect) -> CGPoint {
    point(0.4 + 0.45 * progress, 0.7 - 0.58 * progress, in: rect)
}

private struct Graticule: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for i in 1..<8 {
            let x = rect.width * CGFloat(i) / 8
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: rect.height))
        }
        for i in 1..<6 {
            let y = rect.height * CGFloat(i) / 6
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: rect.width, y: y))
        }
        return path
    }
}

private struct TargetLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(0, 0.13, in: rect))
        path.addLine(to: point(1, 0.13, in: rect))
        return path
    }
}

private struct Strand: Shape {
    let index: Int

    func path(in rect: CGRect) -> Path {
        let k = Double(index)
        var path = Path()
        for x in stride(from: 0, through: rect.width, by: 3) {
            let wave = sin(x / (22 + k * 4) + k * 1.7) * (1.5 + k) + sin(x / 9 + k * 4) * 0.8
            let next = CGPoint(x: x, y: rect.height * forkPoint.y + wave)
            if x == 0 { path.move(to: next) } else { path.addLine(to: next) }
        }
        return path
    }
}

private struct Branch: Shape {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let start = point(forkPoint.x, forkPoint.y, in: rect)
        let end = tipPoint(progress, in: rect)
        var path = Path()
        path.move(to: start)
        path.addCurve(
            to: end,
            control1: CGPoint(x: start.x + (end.x - start.x) * 0.5, y: start.y),
            control2: CGPoint(x: end.x - (end.x - start.x) * 0.25, y: end.y + (start.y - end.y) * 0.45)
        )
        return path
    }
}

private struct BranchTip: Shape {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let end = tipPoint(progress, in: rect)
        return Path(ellipseIn: CGRect(x: end.x - 7, y: end.y - 7, width: 14, height: 14))
    }
}

private struct Fork: Shape {
    func path(in rect: CGRect) -> Path {
        let start = point(forkPoint.x, forkPoint.y, in: rect)
        return Path(ellipseIn: CGRect(x: start.x - 5, y: start.y - 5, width: 10, height: 10))
    }
}
