import SwiftUI

extension Font {
    // MARK: - Typography Scale (Modern & Performance-Focused)
    
    // Display (Large headings, hero text) - Bold Rounded Sans-Serif
    static let apexDisplayLarge = Font.system(size: 57, weight: .heavy, design: .rounded)
    static let apexDisplayMedium = Font.system(size: 45, weight: .heavy, design: .rounded)
    static let apexDisplaySmall = Font.system(size: 36, weight: .bold, design: .rounded)
    
    // Headlines (Section headers, important text) - Bold Rounded for Energy
    static let apexHeadlineLarge = Font.system(size: 32, weight: .bold, design: .rounded)
    static let apexHeadlineMedium = Font.system(size: 28, weight: .bold, design: .rounded)
    static let apexHeadlineSmall = Font.system(size: 24, weight: .bold, design: .rounded)
    
    // Titles (Card titles, list headers) - Clean Sans-Serif for Legibility
    static let apexTitleLarge = Font.system(size: 22, weight: .semibold, design: .default)
    static let apexTitleMedium = Font.system(size: 16, weight: .semibold, design: .default)
    static let apexTitleSmall = Font.system(size: 14, weight: .medium, design: .default)
    
    // Body (Main content, descriptions) - Clean Sans-Serif for Snow Glare Legibility
    static let apexBodyLarge = Font.system(size: 16, weight: .regular, design: .default)
    static let apexBodyMedium = Font.system(size: 14, weight: .regular, design: .default)
    static let apexBodySmall = Font.system(size: 12, weight: .regular, design: .default)
    
    // Labels (UI labels, captions) - Clean and Readable
    static let apexLabelLarge = Font.system(size: 14, weight: .medium, design: .default)
    static let apexLabelMedium = Font.system(size: 12, weight: .medium, design: .default)
    static let apexLabelSmall = Font.system(size: 11, weight: .medium, design: .default)
    
    // Monospace (Stats, numbers, data) - Performance Data
    static let apexMonoLarge = Font.system(size: 16, weight: .semibold, design: .monospaced)
    static let apexMonoMedium = Font.system(size: 14, weight: .medium, design: .monospaced)
    static let apexMonoSmall = Font.system(size: 12, weight: .medium, design: .monospaced)
    
    // Special (Branding, hero stats) - Bold Rounded for Impact
    static let apexHeroStat = Font.system(size: 48, weight: .heavy, design: .rounded)
    static let apexBrandTitle = Font.system(size: 28, weight: .black, design: .rounded)
    
    // Performance stats - Extra emphasis for key metrics
    static let apexPerformanceLarge = Font.system(size: 40, weight: .heavy, design: .rounded)
    static let apexPerformanceMedium = Font.system(size: 32, weight: .bold, design: .rounded)
}

// MARK: - Text Styles

struct ApexTextStyle {
    let font: Font
    let color: Color
    let lineSpacing: CGFloat?
    let kerning: CGFloat?
    
    init(font: Font, color: Color = .apexTextPrimary, lineSpacing: CGFloat? = nil, kerning: CGFloat? = nil) {
        self.font = font
        self.color = color
        self.lineSpacing = lineSpacing
        self.kerning = kerning
    }
}

extension ApexTextStyle {
    // MARK: - Predefined Styles
    
    // Hero text for main dashboard stats
    static let heroStat = ApexTextStyle(
        font: .apexHeroStat,
        color: .apexAccent,
        kerning: -1.0
    )
    
    // Large numbers and important metrics
    static let largeStat = ApexTextStyle(
        font: .apexDisplayMedium,
        color: .apexTextPrimary,
        kerning: -0.5
    )
    
    // Section headers
    static let sectionHeader = ApexTextStyle(
        font: .apexHeadlineMedium,
        color: .apexTextPrimary
    )
    
    // Card titles
    static let cardTitle = ApexTextStyle(
        font: .apexTitleLarge,
        color: .apexTextPrimary
    )
    
    // Main body text
    static let body = ApexTextStyle(
        font: .apexBodyLarge,
        color: .apexTextSecondary,
        lineSpacing: 2.0
    )
    
    // Secondary information
    static let caption = ApexTextStyle(
        font: .apexLabelMedium,
        color: .apexTextTertiary
    )
    
    // Monospace stats
    static let monoStat = ApexTextStyle(
        font: .apexMonoLarge,
        color: .apexTextPrimary
    )
    
    // Button text
    static let buttonPrimary = ApexTextStyle(
        font: .apexTitleMedium,
        color: .white
    )
    
    static let buttonSecondary = ApexTextStyle(
        font: .apexTitleMedium,
        color: .apexAccent
    )
}

// MARK: - View Extensions

extension Text {
    func apexStyle(_ style: ApexTextStyle) -> some View {
        self
            .font(style.font)
            .foregroundColor(style.color)
            .lineSpacing(style.lineSpacing ?? 0)
            .kerning(style.kerning ?? 0)
    }
    
    // Convenience methods
    func heroStat() -> some View {
        apexStyle(.heroStat)
    }
    
    func largeStat() -> some View {
        apexStyle(.largeStat)
    }
    
    func sectionHeader() -> some View {
        apexStyle(.sectionHeader)
    }
    
    func cardTitle() -> some View {
        apexStyle(.cardTitle)
    }
    
    func bodyText() -> some View {
        apexStyle(.body)
    }
    
    func captionText() -> some View {
        apexStyle(.caption)
    }
    
    func monoStat() -> some View {
        apexStyle(.monoStat)
    }
}
