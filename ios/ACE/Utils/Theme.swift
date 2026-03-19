import SwiftUI
import UIKit

// ============================================================
// Design System — ACE Tennis App
// Maps to app/globals.css @theme tokens
// Supports Light / Dark themes via UIColor dynamic provider
// ============================================================

extension Color {
    // MARK: - Adaptive Semantic Colors (respond to colorScheme)

    /// Background base: Dark #0F0D0B / Light #F2EDE4
    static let aceBase = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: "0F0D0B")
            : UIColor(hex: "F2EDE4")
    })

    /// Surface cards: Dark #201C18 / Light #FFFFFF
    static let aceSurface = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: "201C18")
            : UIColor(hex: "FFFFFF")
    })

    /// Primary text: Dark #F2EDE4 / Light #0F0D0B
    static let acePrimary = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: "F2EDE4")
            : UIColor(hex: "0F0D0B")
    })

    /// Contrast: Dark #FFFFFF / Light #0F0D0B
    static let aceContrast = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor.white
            : UIColor(hex: "0F0D0B")
    })

    // MARK: - Fixed Colors (same in both themes)

    /// Accent copper: #C4785A
    static let aceAccent = Color(hex: "C4785A")
    /// Premium gold: #C9A86C
    static let acePremium = Color(hex: "C9A86C")
    
    // MARK: - Text-Specific Adaptive Colors

    /// Adaptive Premium Text (Darker in light mode for contrast)
    static let acePremiumText = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: "C9A86C")
            : UIColor(hex: "9E804D")
    })

    /// Adaptive Accent Text (Darker in light mode for contrast)
    static let aceAccentText = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: "C4785A")
            : UIColor(hex: "9E5D43")
    })

    /// Secondary muted: Dark #A09488 / Light #7A6F65
    static let aceSecondary = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: "A09488")
            : UIColor(hex: "7A6F65")
    })

    /// True black: #0F0D0B
    static let aceBlack = Color(hex: "0F0D0B")
    /// Success green: #2D7A4F
    static let aceSuccess = Color(hex: "2D7A4F")
    /// Error red: #C0392B
    static let aceError = Color(hex: "C0392B")
}

// MARK: - Hex Color Initializers

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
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

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}

// MARK: - Typography

extension Font {
    /// Display font for headings (maps to Cormorant)
    static func aceDisplay(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .serif)
    }

    /// Body font (maps to Outfit)
    static func aceBody(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    /// Mono font for stats/numbers (maps to IBM Plex Mono)
    static func aceMono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - View Modifiers

struct AceCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.aceSurface)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct AcePremiumGradient: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(
                LinearGradient(
                    colors: [.acePremium, .aceAccent],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
    }
}

extension View {
    func aceCard() -> some View {
        modifier(AceCardModifier())
    }

    func acePremiumGradient() -> some View {
        modifier(AcePremiumGradient())
    }
}

// MARK: - Button Styles

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
