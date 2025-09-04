import SwiftUI

// MARK: - Color Hex Extension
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
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

extension Color {
    // MARK: - Season-Inspired Color Palette (Precise Hex Values)
    
    // Primary Backgrounds
    static let apexMidnightNavy = Color(hex: "0B1D3A") // Deep alpine night sky
    static let apexCharcoalGray = Color(hex: "1E2A36") // Neutral balance, UI depth
    
    // Primary Text & Cards
    static let apexSnowWhite = Color(hex: "F5F9FC") // Clean snow contrast
    static let apexFrostGray = Color(hex: "DDE4EB") // Secondary labels, subtle dividers
    
    // Accents (Performance & Data)
    static let apexGlacierBlue = Color(hex: "4AB0F5") // Cold speed highlights
    static let apexAlpineTeal = Color(hex: "1FB6A6") // Map overlays, graphs
    static let apexSunsetOrange = Color(hex: "FF7A45") // Achievements, warnings, buttons
    
    // Optional Secondary Accents
    static let apexIceSilver = Color(hex: "C0D4E3") // Frosted UI elements
    static let apexPeakPurple = Color(hex: "6C63FF") // Seasonal challenges, premium highlights
    
    // MARK: - Primary Brand Colors (Updated with Precise Hex)
    static let apexPrimary = apexAlpineTeal
    static let apexAccent = apexGlacierBlue
    static let apexSecondary = apexSunsetOrange
    
    // MARK: - Background Colors (Alpine Theme)
    static let apexBackground = apexMidnightNavy
    static let apexSurface = apexCharcoalGray
    static let apexSurfaceElevated = apexIceSilver.opacity(0.1)
    
    // MARK: - Text Colors (Snow Theme)
    static let apexTextPrimary = apexSnowWhite
    static let apexTextSecondary = apexFrostGray
    static let apexTextTertiary = apexIceSilver
    
    // MARK: - Semantic Colors (Performance Focused)
    static let apexSuccess = apexAlpineTeal
    static let apexWarning = apexSunsetOrange
    static let apexError = Color(hex: "FF4757") // Bright red for errors
    static let apexInfo = apexGlacierBlue
    
    // MARK: - Trail Difficulty Colors (Alpine Theme)
    static let trailGreen = Color(hex: "2ECC71") // Green trails
    static let trailBlue = apexGlacierBlue // Blue trails
    static let trailBlack = apexMidnightNavy // Black trails
    static let trailDoubleBlack = Color(hex: "2C2C2C") // Double black
    static let trailTerrain = apexSunsetOrange // Terrain park
    
    // MARK: - Performance Gradient Colors (Glacier Blue → Alpine Teal → Sunset Orange)
    static let performanceStart = apexGlacierBlue
    static let performanceMid = apexAlpineTeal
    static let performanceEnd = apexSunsetOrange
    
    // MARK: - Speed/Performance Colors (Heatmap Style)
    static let speedSlow = apexGlacierBlue // Cold speed highlights
    static let speedMedium = apexAlpineTeal // Map overlays, graphs
    static let speedFast = apexSunsetOrange // Achievements, warnings
    static let speedExtremeSpeed = Color(hex: "FF4757") // Extreme speed warning
    
    // MARK: - Utility Colors (Frosted Theme)
    static let apexDivider = apexIceSilver.opacity(0.3)
    static let apexOverlay = apexMidnightNavy.opacity(0.8)
    
    // MARK: - Programmatic Gradients (Alpine Performance)
    
    // Primary brand gradient (Alpine Teal → Glacier Blue)
    static let apexGradient = LinearGradient(
        colors: [apexAlpineTeal, apexGlacierBlue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Performance gradient (Glacier Blue → Alpine Teal → Sunset Orange)
    static let performanceGradient = LinearGradient(
        colors: [performanceStart, performanceMid, performanceEnd],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    // Mountain sunrise gradient (Midnight Navy → Alpine Teal → Sunset Orange)
    static let mountainSunriseGradient = LinearGradient(
        colors: [apexMidnightNavy, apexAlpineTeal, apexSunsetOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Icy surface gradient (Snow White → Ice Silver)
    static let icySurfaceGradient = LinearGradient(
        colors: [apexSnowWhite.opacity(0.05), apexIceSilver.opacity(0.1)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    // Premium gradient (Peak Purple → Sunset Orange)
    static let premiumGradient = LinearGradient(
        colors: [apexPeakPurple, apexSunsetOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Helper Methods
    
    static func trailDifficultyColor(for difficulty: TrailDifficulty) -> Color {
        switch difficulty {
        case .beginner:
            return .trailGreen
        case .intermediate:
            return .trailBlue
        case .advanced:
            return .trailBlack
        case .expert:
            return .trailDoubleBlack
        case .terrain:
            return .trailTerrain
        }
    }
    
    static func speedColor(for speed: Double) -> Color {
        switch speed {
        case 0..<15:
            return .speedSlow
        case 15..<35:
            return .speedMedium
        case 35..<60:
            return .speedFast
        default:
            return .speedExtremeSpeed
        }
    }
}

// MARK: - UIColor Extensions for UIKit Components

extension UIColor {
    static let apexPrimary = UIColor(named: "ApexPrimary") ?? .systemBlue
    static let apexAccent = UIColor(named: "ApexAccent") ?? .systemOrange
    static let apexBackground = UIColor(named: "ApexBackground") ?? .systemBackground
    static let apexSurface = UIColor(named: "ApexSurface") ?? .secondarySystemBackground
}
