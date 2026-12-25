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
    /// `reach` is how far the branch has climbed, 0...1. Above 0.75 it has crossed the red line.
    static func image(reach: CGFloat, side: CGFloat = 180) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { renderer in
            // Drawn on a 300 point grid with y going up.
            renderer.cgContext.translateBy(x: 0, y: side)
            renderer.cgContext.scaleBy(x: side / 300, y: -side / 300)
            draw(reach: reach, in: renderer.cgContext)
        }
    }

    private static func draw(reach: CGFloat, in context: CGContext) {
        UIColor.walnut.setFill()
        UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: 300, height: 300), cornerRadius: 46).fill()
        let glass = UIBezierPath(roundedRect: CGRect(x: 16, y: 16, width: 268, height: 268), cornerRadius: 34)
        UIColor.crt.setFill()
        glass.fill()
        glass.addClip()

        for i in stride(from: CGFloat(48), to: 284, by: 34) {
            stroke(segment(CGPoint(x: i, y: 16), CGPoint(x: i, y: 284)), .amber.withAlphaComponent(0.09), 1)
            stroke(segment(CGPoint(x: 16, y: i), CGPoint(x: 284, y: i)), .amber.withAlphaComponent(0.09), 1)
        }
        let limit = segment(CGPoint(x: 16, y: 226), CGPoint(x: 284, y: 226))
        limit.setLineDash([9, 7], count: 2, phase: 0)
        stroke(limit, .redline, 3)

        // The timeline: several strands that wander and rejoin.
        for strand in 0..<5 {
            let k = CGFloat(strand)
            let path = UIBezierPath()
            for x in stride(from: CGFloat(0), through: 300, by: 3) {
                let y = 104 + sin(x / (19 + k * 3) + k * 1.7) * (1.5 + k) + sin(x / 7 + k * 4) * 0.8
                if x == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
            }
            stroke(path, strand == 0 ? .amber : .amber.withAlphaComponent(0.45), strand == 0 ? 4.5 : 1.4)
        }

        // The branch peels off toward the red line.
        let start = CGPoint(x: 96, y: 104)
        let end = CGPoint(x: 152 + 92 * reach, y: 130 + 128 * reach)
        for (i, offset) in [CGFloat(0), 9, -8].enumerated() {
            let branch = UIBezierPath()
            branch.move(to: start)
            branch.addCurve(
                to: CGPoint(x: end.x + offset, y: end.y - abs(offset) * 1.3),
                controlPoint1: CGPoint(x: start.x + 62, y: start.y + offset * 0.3),
                controlPoint2: CGPoint(x: end.x - 42 + offset, y: end.y - 66)
            )
            stroke(branch, i == 0 ? .amber : .amber.withAlphaComponent(0.5), i == 0 ? 4.5 : 1.6)
        }
        let tip = UIBezierPath(ovalIn: CGRect(x: end.x - 8, y: end.y - 8, width: 16, height: 16))
        UIColor.crt.setFill()
        tip.fill()
        stroke(tip, reach > 0.75 ? .redline : .amber, 4)
        UIColor.paper.setFill()
        UIBezierPath(ovalIn: CGRect(x: start.x - 6, y: start.y - 6, width: 12, height: 12)).fill()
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
