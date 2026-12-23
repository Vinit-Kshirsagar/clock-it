import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r, g, b, a: Double
        switch cleaned.count {
        case 8:
            r = Double((value & 0xFF00_0000) >> 24) / 255
            g = Double((value & 0x00FF_0000) >> 16) / 255
            b = Double((value & 0x0000_FF00) >> 8) / 255
            a = Double(value & 0x0000_00FF) / 255
        case 6:
            r = Double((value & 0xFF0000) >> 16) / 255
            g = Double((value & 0x00FF00) >> 8) / 255
            b = Double(value & 0x0000FF) / 255
            a = 1
        default:
            r = 1; g = 1; b = 1; a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

extension Font {
    static func clock(_ token: String, size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch token {
        case "serif":
            return .system(size: size, weight: weight, design: .serif)
        case "mono":
            return .system(size: size, weight: weight, design: .monospaced)
        case "rounded":
            return .system(size: size, weight: weight, design: .rounded)
        case "display":
            return .system(size: size, weight: weight, design: .serif).width(.expanded)
        default:
            return .system(size: size, weight: weight, design: .default)
        }
    }
}
