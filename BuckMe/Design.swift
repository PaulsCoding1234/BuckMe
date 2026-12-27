import SwiftUI

/// Every measurement in the app is written in "design units": the reference
/// screenshots flattened to a 900-unit-wide screen. `u()` converts to points.
enum Design {
    static var scale: CGFloat = 402.0 / 900.0
}

func u(_ value: CGFloat) -> CGFloat { value * Design.scale }

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }

    // Colours sampled from the reference screenshots.
    static let cream = Color(hex: 0xF2E6CB)
    static let creamSheet = Color(hex: 0xF7EBD1)
    static let creamPage = Color(hex: 0xF3E7CD)
    static let creamText = Color(hex: 0xF7EACF)
    static let panelPink = Color(hex: 0xF0D4C2)
    static let ink = Color(hex: 0x41332A)
    static let inkSoft = Color(hex: 0x5D4C3E)
    static let inkMuted = Color(hex: 0x8E7B67)
    static let hairline = Color(hex: 0xDFCDB1)
    static let pillLine = Color(hex: 0xBFA78E)
    static let purple = Color(hex: 0x773C9B)
    static let purpleButton = Color(hex: 0x7230A2)
    static let focusLine = Color(hex: 0x4B2F4C)
    static let scrollThumb = Color(hex: 0xD6B9AF)
}

extension LinearGradient {
    /// Purple-to-pink fade used on badges, ticks and locks.
    static let badge = LinearGradient(colors: [Color(hex: 0x7B35B2), Color(hex: 0xC963BF)],
                                      startPoint: .top, endPoint: .bottom)
    static let badgeLine = LinearGradient(colors: [Color(hex: 0x874A9D), Color(hex: 0xBE72B4)],
                                          startPoint: .top, endPoint: .bottom)
}

/// The type styles that appear in the screenshots.
enum TypeStyle {
    case body, title, bodyBold, money, moneyHuge, cardMoney, finder

    var font: Font {
        switch self {
        case .body: .system(size: u(47), weight: .regular)
        case .title, .bodyBold: .system(size: u(46), weight: .semibold)
        case .money: .system(size: u(66), weight: .semibold)
        case .moneyHuge: .system(size: u(110), weight: .semibold)
        case .cardMoney: .custom("HelveticaNeue-Bold", fixedSize: u(110))
        case .finder: .custom("HelveticaNeue-Bold", fixedSize: u(64))
        }
    }

    var tracking: CGFloat {
        switch self {
        case .body: u(0.9)
        case .title, .bodyBold: u(0.9)
        case .money: u(0.8)
        case .moneyHuge: u(1.8)
        case .cardMoney: 0
        case .finder: u(2)
        }
    }
}

extension Text {
    func style(_ style: TypeStyle, _ color: Color) -> Text {
        font(style.font).tracking(style.tracking).foregroundColor(color)
    }
}

extension View {
    /// Places a view inside a top-leading ZStack using design units.
    func at(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ alignment: Alignment = .center) -> some View {
        frame(width: u(w), height: u(h), alignment: alignment).offset(x: u(x), y: u(y))
    }

    /// Places a single line of text starting at `x`, vertically centred on `midY`.
    func line(_ x: CGFloat, midY: CGFloat) -> some View {
        fixedSize().frame(height: u(80)).offset(x: u(x), y: u(midY - 40))
    }
}
