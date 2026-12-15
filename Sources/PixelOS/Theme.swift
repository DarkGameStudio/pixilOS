import Foundation
import SwiftUI
import PixelCore

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}

/// Palette: ink, aged paper, vermilion seal, temple gold, jade, lapis and lotus pink.
enum Zen {
    static let ink = Color(hex: 0x1F1A16)
    static let inkSoft = Color(hex: 0x332B24)
    static let night = Color(hex: 0x11141F)
    static let paper = Color(hex: 0xF4EAD5)
    static let paperDim = Color(hex: 0xE5D6B8)
    static let paperShade = Color(hex: 0xCDB893)
    static let vermilion = Color(hex: 0xC54A33)
    static let gold = Color(hex: 0xD9A441)
    static let goldLight = Color(hex: 0xF0CE7E)
    static let jade = Color(hex: 0x56856A)
    static let lapis = Color(hex: 0x3D6079)
    static let lotus = Color(hex: 0xCF7889)
}

extension Font {
    /// Monospaced pixel-ish UI font.
    static func pixel(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    /// Serif (Songti-like) font for sutras and koans.
    static func zen(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

enum ZenClock {
    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy.MM.dd EEE"
        return f
    }()

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    static func date(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }

    static func time(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }
}
