import SwiftUI

// MARK: - Color Palette
extension Color {
    // Backgrounds
    static let rfBackground = Color(hex: "#F8FAFC")
    static let rfBackgroundSecondary = Color(hex: "#EEF2F7")
    static let rfBackgroundDeep = Color(hex: "#E5EAF2")
    // Cards
    static let rfCard = Color.white
    static let rfCardSecondary = Color(hex: "#F1F5F9")
    // Dividers
    static let rfDivider = Color(hex: "#E2E8F0")
    static let rfDividerStrong = Color(hex: "#CBD5E1")
    // Accent Blue
    static let rfAccent = Color(hex: "#3B82F6")
    static let rfAccentActive = Color(hex: "#2563EB")
    static let rfAccentSoft = Color(hex: "#60A5FA")
    // Accent Orange
    static let rfOrange = Color(hex: "#F97316")
    static let rfOrangeSoft = Color(hex: "#FB923C")
    static let rfOrangeLight = Color(hex: "#FDBA74")
    // Status
    static let rfSuccess = Color(hex: "#22C55E")
    static let rfWarning = Color(hex: "#FACC15")
    static let rfError = Color(hex: "#EF4444")
    static let rfInfo = Color(hex: "#3B82F6")
    // Text
    static let rfTextPrimary = Color(hex: "#0F172A")
    static let rfTextSecondary = Color(hex: "#475569")
    static let rfTextDisabled = Color(hex: "#94A3B8")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

// MARK: - Typography
struct RFFont {
    static func largeTitle(_ weight: Font.Weight = .bold) -> Font { .system(size: 34, weight: weight, design: .rounded) }
    static func title(_ weight: Font.Weight = .bold) -> Font { .system(size: 28, weight: weight, design: .rounded) }
    static func title2(_ weight: Font.Weight = .semibold) -> Font { .system(size: 22, weight: weight, design: .rounded) }
    static func title3(_ weight: Font.Weight = .semibold) -> Font { .system(size: 20, weight: weight, design: .rounded) }
    static func headline(_ weight: Font.Weight = .semibold) -> Font { .system(size: 17, weight: weight, design: .rounded) }
    static func body(_ weight: Font.Weight = .regular) -> Font { .system(size: 16, weight: weight, design: .rounded) }
    static func callout(_ weight: Font.Weight = .regular) -> Font { .system(size: 15, weight: weight, design: .rounded) }
    static func subheadline(_ weight: Font.Weight = .medium) -> Font { .system(size: 14, weight: weight, design: .rounded) }
    static func footnote(_ weight: Font.Weight = .regular) -> Font { .system(size: 13, weight: weight, design: .rounded) }
    static func caption(_ weight: Font.Weight = .regular) -> Font { .system(size: 12, weight: weight, design: .rounded) }
}

// MARK: - Shadows
struct RFShadow {
    static let card = Shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
    static let button = Shadow(color: Color.rfAccent.opacity(0.25), radius: 8, x: 0, y: 4)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

extension View {
    func rfCardShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
    func rfButtonShadow() -> some View {
        self.shadow(color: Color.rfAccent.opacity(0.25), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Button Styles
struct RFPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(RFFont.headline())
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color.rfAccent)
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
            .rfButtonShadow()
    }
}

struct RFSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(RFFont.headline())
            .foregroundColor(.rfTextPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color.rfDivider)
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct RFSmallButtonStyle: ButtonStyle {
    var color: Color = .rfAccent
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(RFFont.subheadline(.semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(color)
            .cornerRadius(10)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
