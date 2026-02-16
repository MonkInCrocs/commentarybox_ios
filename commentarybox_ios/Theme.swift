import SwiftUI

extension Color {
    static let appAccent = Color("AccentColor")
    static let bannerBlue = Color(red: 70/255, green: 88/255, blue: 214/255) // #4658d6
    static let cardStroke = Color(hex: "f9ea32")
    static let appYellow = Color(hex: "f9ea32")
    static let appLightBlue = Color(hex: "00bfff")
    
    // MARK: - Adaptive Colors for Light/Dark Mode
    /// Adaptive background color: black in dark mode, white in light mode
    static let adaptiveBackground = Color(uiColor: .systemBackground)
    
    /// Adaptive card background: dark gray in dark mode, light gray in light mode
    static let adaptiveCardBackground = Color(uiColor: .secondarySystemBackground)
    
    /// Adaptive text color: white in dark mode, black in light mode
    static let adaptiveText = Color(uiColor: .label)
    
    /// Adaptive secondary text color
    static let adaptiveSecondaryText = Color(uiColor: .secondaryLabel)

    static func randomSVGGradient() -> LinearGradient {
        let colors = [appYellow, appLightBlue].shuffled()
        let startPoints: [UnitPoint] = [.top, .leading, .topLeading, .topTrailing]
        let endPoints: [UnitPoint] = [.bottom, .trailing, .bottomLeading, .bottomTrailing]
        return LinearGradient(
            colors: colors,
            startPoint: startPoints.randomElement() ?? .topLeading,
            endPoint: endPoints.randomElement() ?? .bottomTrailing
        )
    }
}

extension ShapeStyle where Self == Color {
    static var appAccent: Color { .appAccent }
    static var cardStroke: Color { .cardStroke }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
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

// MARK: - Custom Fonts
extension Font {
    // Racing Sans One - For numbers and scores
    static func appNumber(size: CGFloat = 17) -> Font {
        return .custom("RacingSansOne-Regular", size: size)
    }
    
    // Sansation - For text content
    static func appBody(size: CGFloat = 17) -> Font {
        return .custom("Sansation-Regular", size: size)
    }
    
    static func appBodyBold(size: CGFloat = 17) -> Font {
        return .custom("Sansation-Bold", size: size)
    }
    
    static func appBodyLight(size: CGFloat = 17) -> Font {
        return .custom("Sansation-Light", size: size)
    }
    
    static func appHeadline(size: CGFloat = 22) -> Font {
        return .custom("Sansation-Bold", size: size)
    }
    
    static func appTitle(size: CGFloat = 28) -> Font {
        return .custom("Sansation-Bold", size: size)
    }
    
    static func appCaption(size: CGFloat = 12) -> Font {
        return .custom("Sansation-Regular", size: size)
    }
}
