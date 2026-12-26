//
//  Palette.swift
//  addictshun
//

import UIKit

/// One set of colours for the shields and the app.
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
    /// The burnt orange of the device on the home screen.
    static let shell = UIColor(hex: 0xC06A2B)
}
