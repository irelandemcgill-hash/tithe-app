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
                .font(TitheTypography.bodyMedium)
                .tracking(1.5)
                .textCase(.uppercase)
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(backgroundColor)
                .cornerRadius(TitheRadius.none)
                .overlay(
                    Rectangle()
                        .strokeBorder(borderColor, lineWidth: style == .secondary ? 1 : 0)
                )
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: return TitheColors.skyeDeep
        case .secondary: return TitheColors.cream
        case .subtle: return TitheColors.cream.opacity(TitheOpacity.heavy)
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return TitheColors.cream
        case .secondary: return .clear
        case .subtle: return .clear
        }
    }

    private var borderColor: Color {
        switch style {
        case .secondary: return TitheColors.cream.opacity(TitheOpacity.medium)
        default: return .clear
        }
    }
}
