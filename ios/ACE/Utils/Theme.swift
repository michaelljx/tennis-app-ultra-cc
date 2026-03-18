import SwiftUI

// ============================================================
// Design System — ACE Tennis App
// Maps to app/globals.css @theme tokens
// ============================================================

extension Color {
    // MARK: - Semantic Colors (Dark theme primary)

    /// Background base: #0F0D0B
    static let aceBase = Color(hex: "0F0D0B")
    /// Surface cards: #201C18
    static let aceSurface = Color(hex: "201C18")
    /// Primary text: #F2EDE4
    static let acePrimary = Color(hex: "F2EDE4")
    /// Accent copper: #C4785A
    static let aceAccent = Color(hex: "C4785A")
    /// Premium gold: #C9A86C
    static let acePremium = Color(hex: "C9A86C")
    /// Secondary muted: #A09488
    static let aceSecondary = Color(hex: "A09488")
    /// True black: #0F0D0B
    static let aceBlack = Color(hex: "0F0D0B")
    /// Contrast white: #FFFFFF
    static let aceContrast = Color.white
    /// Success green: #2D7A4F
    static let aceSuccess = Color(hex: "2D7A4F")
    /// Error red: #C0392B
    static let aceError = Color(hex: "C0392B")

    // MARK: - Light Theme Variants

    /// Light base: #F2EDE4
    static let aceBaseLight = Color(hex: "F2EDE4")
    /// Light surface: #FFFFFF
    static let aceSurfaceLight = Color.white
    /// Light primary: #0F0D0B
    static let acePrimaryLight = Color(hex: "0F0D0B")
}

// MARK: - Hex Color Initializer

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
