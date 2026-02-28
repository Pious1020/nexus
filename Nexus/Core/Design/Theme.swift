import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

enum Theme {
    static let background = Color(hex: 0x0A0A0F)
    static let backgroundSecondary = Color(hex: 0x141423)
    static let accent = Color(hex: 0xA78BFA)
    static let accentSoft = Color(hex: 0xC4B5FD)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.72)
    static let border = Color.white.opacity(0.2)
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

#if canImport(UIKit)
extension Color {
    var uiColor: UIColor {
        UIColor(self)
    }
}
#endif
