import SwiftUI

// MARK: - Color Hex Initializer

extension Color {
    /// Initialize a Color from a hex string (e.g. "1B3A2D" or "#1B3A2D").
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a: UInt64
        let r: UInt64
        let g: UInt64
        let b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Color Palette

extension Color {
    /// Deep green — primary background
    static let titheGreen = Color(red: 0.082, green: 0.165, blue: 0.118)

    /// Rich brown — cards and accents
    static let titheBrown = Color(red: 0.376, green: 0.255, blue: 0.180)

    /// Cream — text on dark, light backgrounds
    static let titheCream = Color(red: 0.961, green: 0.941, blue: 0.906)

    /// Warm cream — slightly warmer for the "promise" screen background
    static let titheWarmCream = Color(red: 0.949, green: 0.929, blue: 0.886)

    /// Subtle chartreuse — accent highlights
    static let titheChartreuse = Color(red: 0.698, green: 0.745, blue: 0.329)

    /// Gold — card borders, selection states
    static let titheGold = Color(red: 0.804, green: 0.718, blue: 0.525)

    /// Muted cream for secondary text
    static let titheCreamMuted = Color(red: 0.961, green: 0.941, blue: 0.906).opacity(0.6)
}

// MARK: - Typography

struct TitheFont {
    /// Large serif for thesis statements and headlines
    static func serif(_ size: CGFloat) -> Font {
        .system(size: size, design: .serif)
    }

    /// Clean sans-serif for body and UI
    static func body(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    /// Medium weight sans-serif
    static func medium(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }

    /// Light weight for subtle text
    static func light(_ size: CGFloat) -> Font {
        .system(size: size, weight: .light, design: .default)
    }

    /// Semibold for emphasis
    static func semibold(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .default)
    }
}

// MARK: - Shared Components

struct TitheContinueButton: View {
    let title: String
    var style: ButtonStyle = .primary
    let action: () -> Void

    enum ButtonStyle {
        case primary
        case secondary
        case subtle
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(TitheFont.medium(17))
                .tracking(1.5)
                .textCase(.uppercase)
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(backgroundColor)
                .cornerRadius(0)
                .overlay(
                    Rectangle()
                        .strokeBorder(borderColor, lineWidth: style == .secondary ? 1 : 0)
                )
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: return .titheGreen
        case .secondary: return .titheCream
        case .subtle: return .titheCreamMuted
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return .titheCream
        case .secondary: return .clear
        case .subtle: return .clear
        }
    }

    private var borderColor: Color {
        switch style {
        case .secondary: return .titheCream.opacity(0.3)
        default: return .clear
        }
    }
}

struct ProgressDots: View {
    let total: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { index in
                Circle()
                    .fill(index == current ? Color.titheCream : Color.titheCream.opacity(0.25))
                    .frame(width: 6, height: 6)
                    .animation(.easeInOut(duration: 0.3), value: current)
            }
        }
    }
}
