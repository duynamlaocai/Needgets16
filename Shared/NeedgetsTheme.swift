import SwiftUI

public enum NeedgetsPalette: String, Codable, CaseIterable, Identifiable {
    case cinnabar       // Chu sa (đỏ lịch cổ điển)
    case creamJar       // Kem giấy ấm
    case blackGlass     // Kính đen sang trọng
    case duskGlass      // Kính đêm tím xanh
    case daoGlass       // Hoa đào hồng nhẹ
    case blushGold      // Nhũ vàng hồng
    case clay           // Đất nung
    case cocoa          // Ca cao
    case cosmos         // Vũ trụ xanh đậm
    case envelopeRed    // Phong bao đỏ Tết
    case eggshell       // Vỏ trứng tối giản
    case charcoalPrint  // Than chì in ấn
    case butter         // Màu bơ vàng dịu
    case sage           // Xanh lá xô thơm
    case bluePen        // Bút bi xanh

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .cinnabar: return "Chu sa"
        case .creamJar: return "Kem giấy"
        case .blackGlass: return "Kính đen"
        case .duskGlass: return "Kính đêm"
        case .daoGlass: return "Hoa đào"
        case .blushGold: return "Nhũ vàng"
        case .clay: return "Đất nung"
        case .cocoa: return "Ca cao"
        case .cosmos: return "Vũ trụ"
        case .envelopeRed: return "Phong bao đỏ"
        case .eggshell: return "Vỏ trứng"
        case .charcoalPrint: return "Than chì"
        case .butter: return "Màu bơ"
        case .sage: return "Xanh xô thơm"
        case .bluePen: return "Bút xanh"
        }
    }

    public var backgroundColors: [Color] {
        switch self {
        case .cinnabar:      return [Color(hex: 0xC83E2B), Color(hex: 0x9E261A)]
        case .creamJar:      return [Color(hex: 0xFBF6EC), Color(hex: 0xF2E8D5)]
        case .blackGlass:    return [Color(hex: 0x16171B), Color(hex: 0x0B0C0E)]
        case .duskGlass:     return [Color(hex: 0x202642), Color(hex: 0x121526)]
        case .daoGlass:      return [Color(hex: 0xFDECEF), Color(hex: 0xF6D5DE)]
        case .blushGold:     return [Color(hex: 0xF9EDE5), Color(hex: 0xEDD4B8)]
        case .clay:          return [Color(hex: 0xC57A5B), Color(hex: 0x9F5A3E)]
        case .cocoa:         return [Color(hex: 0x453129), Color(hex: 0x2A1D18)]
        case .cosmos:        return [Color(hex: 0x0F1C3A), Color(hex: 0x070D1D)]
        case .envelopeRed:   return [Color(hex: 0xB81D24), Color(hex: 0x7D0F16)]
        case .eggshell:      return [Color(hex: 0xF7F7F5), Color(hex: 0xECECE8)]
        case .charcoalPrint: return [Color(hex: 0x262628), Color(hex: 0x1A1A1C)]
        case .butter:        return [Color(hex: 0xFFF5CC), Color(hex: 0xF7E399)]
        case .sage:          return [Color(hex: 0xE6EFE6), Color(hex: 0xCFDDCF)]
        case .bluePen:       return [Color(hex: 0x1D4ED8), Color(hex: 0x1E3A8A)]
        }
    }

    public var primaryText: Color {
        switch self {
        case .creamJar, .daoGlass, .blushGold, .eggshell, .butter, .sage:
            return Color(hex: 0x1E1C1A)
        default:
            return Color(hex: 0xFAF8F5)
        }
    }

    public var secondaryText: Color {
        primaryText.opacity(0.68)
    }

    public var accentColor: Color {
        switch self {
        case .cinnabar, .envelopeRed: return Color(hex: 0xFFD57E)
        case .creamJar, .eggshell:    return Color(hex: 0xC83E2B)
        case .blackGlass:             return Color(hex: 0xFF7A59)
        case .duskGlass:              return Color(hex: 0x8BA8FF)
        case .daoGlass:               return Color(hex: 0xC2385D)
        case .blushGold:              return Color(hex: 0x9B6A33)
        case .clay:                   return Color(hex: 0xFFF0D9)
        case .cocoa:                  return Color(hex: 0xE8B88A)
        case .cosmos:                 return Color(hex: 0x7DD3FC)
        case .charcoalPrint:          return Color(hex: 0xE5B869)
        case .butter:                 return Color(hex: 0x9A5B13)
        case .sage:                   return Color(hex: 0x2E6B47)
        case .bluePen:                return Color(hex: 0xBAE6FD)
        }
    }

    public var cardOverlay: Color {
        switch self {
        case .creamJar, .daoGlass, .blushGold, .eggshell, .butter, .sage:
            return Color.black.opacity(0.06)
        default:
            return Color.white.opacity(0.10)
        }
    }

    public var gradient: LinearGradient {
        LinearGradient(colors: backgroundColors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

public enum NeedgetsFontStyle: String, Codable, CaseIterable, Identifiable {
    case rounded
    case serif
    case monospaced
    case script // PlaywriteUSTrad

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .rounded: return "Tròn mềm"
        case .serif: return "Cổ điển"
        case .monospaced: return "Kỹ thuật số"
        case .script: return "Viết tay"
        }
    }

    public func font(size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        switch self {
        case .rounded:
            return .system(size: size, weight: weight, design: .rounded)
        case .serif:
            return .system(size: size, weight: weight, design: .serif)
        case .monospaced:
            return .system(size: size, weight: weight, design: .monospaced)
        case .script:
            return .custom("PlaywriteUSTrad-Regular", size: size)
        }
    }
}

public extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255.0,
            green: Double((hex >> 8) & 0xff) / 255.0,
            blue: Double(hex & 0xff) / 255.0,
            opacity: alpha
        )
    }
}

public extension View {
    /// iOS 16 & iOS 17+ compatible WidgetKit background modifier.
    @ViewBuilder
    func needgetsWidgetBackground<V: View>(@ViewBuilder _ backgroundView: () -> V) -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(for: .widget) {
                backgroundView()
            }
        } else {
            self.background(backgroundView())
        }
    }
}
