//
//  TimelineEmblem.swift
//  ShunBlock
//
//  The shield art: your timeline on a small CRT, with a branch heading for the red line.
//

import UIKit

extension UIColor {
    private convenience init(hex: Int) {
        self.init(red: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
    }

    static let umber = UIColor(hex: 0x22150E)
    static let crt = UIColor(hex: 0x160D08)
    static let walnut = UIColor(hex: 0x4A2E1C)
    static let amber = UIColor(hex: 0xF2A33A)
    static let paper = UIColor(hex: 0xEAD9B8)
    static let redline = UIColor(hex: 0xD4532E)
}

enum TimelineEmblem {
    /// The largest icon iOS shows on a shield is 120 x 80 points, so the art fills that exactly.
    static let size = CGSize(width: 120, height: 80)

    /// `reach` is how far the branch has climbed, 0...1. Above 0.75 it has crossed the red line.
    static func image(reach: CGFloat) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { renderer in
            // Drawn on a 360 x 240 grid with y going up.
            renderer.cgContext.translateBy(x: 0, y: size.height)
            renderer.cgContext.scaleBy(x: size.width / 360, y: -size.height / 240)
            draw(reach: reach, in: renderer.cgContext)
        }
    }

    private static func draw(reach: CGFloat, in context: CGContext) {
        UIColor.walnut.setFill()
        UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: 360, height: 240), cornerRadius: 36).fill()
        let glass = UIBezierPath(roundedRect: CGRect(x: 8, y: 8, width: 344, height: 224), cornerRadius: 29)
        UIColor.crt.setFill()
        glass.fill()
        glass.addClip()

        for x in stride(from: CGFloat(48), to: 352, by: 44) {
            stroke(segment(CGPoint(x: x, y: 8), CGPoint(x: x, y: 232)), .amber.withAlphaComponent(0.1), 1.5)
        }
        for y in stride(from: CGFloat(52), to: 232, by: 44) {
            stroke(segment(CGPoint(x: 8, y: y), CGPoint(x: 352, y: y)), .amber.withAlphaComponent(0.1), 1.5)
        }
        let limit = segment(CGPoint(x: 8, y: 182), CGPoint(x: 352, y: 182))
        limit.setLineDash([15, 11], count: 2, phase: 0)
        stroke(limit, .redline, 5)

        // The timeline: a few strands that wander and rejoin, kept quiet so the branch stands out.
        for strand in 0..<4 {
            let k = CGFloat(strand)
            let path = UIBezierPath()
            for x in stride(from: CGFloat(0), through: 360, by: 3) {
                let y = 56 + sin(x / (23 + k * 4) + k * 1.7) * (2 + k * 1.4) + sin(x / 9 + k * 4)
                if x == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
            }
            stroke(path, .amber.withAlphaComponent(strand == 0 ? 0.6 : 0.3), strand == 0 ? 6 : 2.5)
        }

        // The branch peels off toward the red line.
        let start = CGPoint(x: 74, y: 56)
        let end = CGPoint(x: 192 + 122 * reach, y: 104 + 108 * reach)
        for (i, offset) in [CGFloat(14), -13, 0].enumerated() {
            let branch = UIBezierPath()
            branch.move(to: start)
            branch.addCurve(
                to: CGPoint(x: end.x + offset, y: end.y - abs(offset) * 1.3),
                controlPoint1: CGPoint(x: start.x + 88, y: start.y + offset * 0.3),
                controlPoint2: CGPoint(x: end.x - 50 + offset, y: end.y - 74)
            )
            stroke(branch, i == 2 ? .amber : .amber.withAlphaComponent(0.5), i == 2 ? 12 : 3.5)
        }
        let tip = UIBezierPath(ovalIn: CGRect(x: end.x - 15, y: end.y - 15, width: 30, height: 30))
        UIColor.crt.setFill()
        tip.fill()
        stroke(tip, reach > 0.75 ? .redline : .amber, 9)
        UIColor.paper.setFill()
        UIBezierPath(ovalIn: CGRect(x: start.x - 11, y: start.y - 11, width: 22, height: 22)).fill()
    }

    private static func segment(_ from: CGPoint, _ to: CGPoint) -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: from)
        path.addLine(to: to)
        return path
    }

    private static func stroke(_ path: UIBezierPath, _ color: UIColor, _ width: CGFloat) {
        color.setStroke()
        path.lineWidth = width
        path.lineCapStyle = .round
        path.stroke()
    }
}
