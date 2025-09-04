import SwiftUI

// MARK: - Modern Hero Stat Card

struct ModernHeroStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let gradient: LinearGradient
    let isAnimated: Bool
    
    @State private var animationOffset: CGFloat = 0
    @State private var isVisible = false
    
    init(title: String, value: String, subtitle: String, icon: String, gradient: LinearGradient, isAnimated: Bool = false) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.gradient = gradient
        self.isAnimated = isAnimated
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Icon with subtle animation
            ZStack {
                Circle()
                    .fill(Color.apexIcyWhite.opacity(0.1))
                    .frame(width: 80, height: 80)
                    .offset(x: isAnimated ? animationOffset : 0)
                    .animation(
                        .easeInOut(duration: 3.0).repeatForever(autoreverses: true),
                        value: animationOffset
                    )
                
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(.apexIcyWhite)
            }
            
            // Main content
            VStack(spacing: 12) {
                Text(value)
                    .font(.apexPerformanceLarge)
                    .foregroundColor(.apexIcyWhite)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .scaleEffect(isVisible ? 1.0 : 0.8)
                    .opacity(isVisible ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2), value: isVisible)
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.apexTitleLarge)
                        .foregroundColor(.apexIcyWhite.opacity(0.9))
                    
                    Text(subtitle)
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexIcyWhite.opacity(0.7))
                }
                .opacity(isVisible ? 1.0 : 0.0)
                .animation(.easeOut(duration: 0.6).delay(0.4), value: isVisible)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .frame(height: 240)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(gradient)
                .shadow(color: gradient.stops.first?.color.opacity(0.25) ?? .clear, radius: 20, x: 0, y: 12)
        )
        .onAppear {
            isVisible = true
            if isAnimated {
                animationOffset = 10
            }
        }
    }
}

// MARK: - Modern Stat Card

struct ModernStatCard: View {
    enum Size {
        case small, medium, large
        
        var height: CGFloat {
            switch self {
            case .small: return 100
            case .medium: return 120
            case .large: return 140
            }
        }
        
        var iconSize: Font {
            switch self {
            case .small: return .title3
            case .medium: return .title2
            case .large: return .title
            }
        }
        
        var valueFont: Font {
            switch self {
            case .small: return .apexTitleLarge
            case .medium: return .apexDisplaySmall
            case .large: return .apexPerformanceMedium
            }
        }
    }
    
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    let size: Size
    
    @State private var isVisible = false
    
    init(title: String, value: String, subtitle: String, icon: String, color: Color, size: Size = .medium) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.color = color
        self.size = size
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with icon
            HStack {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(size.iconSize)
                        .foregroundColor(color)
                }
                
                Spacer()
                
                // Trend indicator (optional)
                // Image(systemName: "arrow.up.right")
                //     .font(.caption)
                //     .foregroundColor(.apexSuccess)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(value)
                    .font(size.valueFont)
                    .fontWeight(.bold)
                    .foregroundColor(.apexTextPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .scaleEffect(isVisible ? 1.0 : 0.9)
                    .opacity(isVisible ? 1.0 : 0.0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: isVisible)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.apexLabelLarge)
                        .foregroundColor(.apexTextSecondary)
                    
                    Text(subtitle)
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
                .opacity(isVisible ? 1.0 : 0.0)
                .animation(.easeOut(duration: 0.5).delay(0.2), value: isVisible)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: size.height)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.apexSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.icySurfaceGradient)
                )
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
        .scaleEffect(isVisible ? 1.0 : 0.95)
        .opacity(isVisible ? 1.0 : 0.0)
        .animation(.spring(response: 0.7, dampingFraction: 0.8), value: isVisible)
        .onAppear {
            isVisible = true
        }
    }
}

// MARK: - Modern Live Session Card

struct ModernLiveSessionCard: View {
    let session: SkiSession
    @EnvironmentObject var trackingManager: TrackingManager
    
    @State private var currentTime = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 20) {
            // Live indicator and duration
            HStack {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 10, height: 10)
                        .scaleEffect(1.0)
                        .animation(.easeInOut(duration: 1).repeatForever(), value: true)
                    
                    Text("LIVE SESSION")
                        .font(.apexLabelMedium)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
                
                Spacer()
                
                Text(formatDuration(currentTime.timeIntervalSince(session.startTime)))
                    .font(.apexMonoLarge)
                    .foregroundColor(.apexGlacierTeal)
            }
            
            // Current activity status
            currentActivityView
            
            // Live stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                LiveStatItem(
                    title: "Runs",
                    value: "\(session.runs.count)",
                    icon: "mountain.2.fill",
                    color: .apexAlpineBlue
                )
                
                LiveStatItem(
                    title: "Vertical",
                    value: formatVertical(session.totalVertical),
                    icon: "arrow.up",
                    color: .apexGlacierTeal
                )
                
                LiveStatItem(
                    title: "Speed",
                    value: "\(Int(trackingManager.currentSpeed))",
                    icon: "speedometer",
                    color: speedColor(for: trackingManager.currentSpeed),
                    subtitle: "km/h"
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.apexSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                colors: [.red.opacity(0.3), .apexGlacierTeal.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: .red.opacity(0.1), radius: 16, x: 0, y: 8)
        )
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }
    
    private var currentActivityView: some View {
        HStack {
            Image(systemName: activityIcon)
                .font(.title2)
                .foregroundColor(activityColor)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(activityTitle)
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Text(activitySubtitle)
                    .font(.apexLabelMedium)
                    .foregroundColor(.apexTextSecondary)
            }
            
            Spacer()
            
            // Current elevation
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(trackingManager.currentElevation))m")
                    .font(.apexMonoMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Text("Elevation")
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextTertiary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.apexBackground.opacity(0.5))
        )
    }
    
    // MARK: - Computed Properties
    
    private var activityIcon: String {
        switch trackingManager.currentActivity {
        case .skiing: return "figure.skiing.downhill"
        case .lift: return "cablecar.fill"
        case .stationary: return "pause.circle.fill"
        case .unknown: return "questionmark.circle"
        }
    }
    
    private var activityColor: Color {
        switch trackingManager.currentActivity {
        case .skiing: return .apexAlpineBlue
        case .lift: return .apexGlacierTeal
        case .stationary: return .apexTextTertiary
        case .unknown: return .apexTextTertiary
        }
    }
    
    private var activityTitle: String {
        switch trackingManager.currentActivity {
        case .skiing: return "Skiing"
        case .lift: return "On Lift"
        case .stationary: return "Resting"
        case .unknown: return "Detecting..."
        }
    }
    
    private var activitySubtitle: String {
        switch trackingManager.currentActivity {
        case .skiing: return "Carving turns"
        case .lift: return "Ascending"
        case .stationary: return "Taking a break"
        case .unknown: return "Analyzing movement"
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private func formatVertical(_ meters: Double) -> String {
        let feet = meters * 3.28084
        if feet >= 1000 {
            return String(format: "%.1fk", feet / 1000)
        } else {
            return String(format: "%.0f", feet)
        }
    }
    
    private func speedColor(for speed: Double) -> Color {
        switch speed {
        case 0..<15: return .apexAlpineBlue
        case 15..<35: return .apexGlacierTeal
        case 35..<60: return .apexSunsetOrange
        default: return .red
        }
    }
}

// MARK: - Live Stat Item

struct LiveStatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let subtitle: String?
    
    init(title: String, value: String, icon: String, color: Color, subtitle: String? = nil) {
        self.title = title
        self.value = value
        self.icon = icon
        self.color = color
        self.subtitle = subtitle
    }
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.apexTitleLarge)
                    .fontWeight(.bold)
                    .foregroundColor(.apexTextPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                VStack(spacing: 2) {
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextTertiary)
                    }
                    
                    Text(title)
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.apexBackground.opacity(0.3))
        )
    }
}

// MARK: - Modern Session Row Card

struct ModernSessionRowCard: View {
    let session: SkiSession
    
    var body: some View {
        HStack(spacing: 16) {
            // Date indicator
            VStack(spacing: 4) {
                Text(session.date, format: .dateTime.day())
                    .font(.apexTitleLarge)
                    .fontWeight(.bold)
                    .foregroundColor(.apexGlacierTeal)
                
                Text(session.date, format: .dateTime.month(.abbreviated))
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextTertiary)
            }
            .frame(width: 44)
            
            // Session info
            VStack(alignment: .leading, spacing: 6) {
                if let resort = session.resort {
                    Text(resort.name)
                        .font(.apexTitleMedium)
                        .foregroundColor(.apexTextPrimary)
                } else {
                    Text("Unknown Resort")
                        .font(.apexTitleMedium)
                        .foregroundColor(.apexTextSecondary)
                }
                
                HStack(spacing: 12) {
                    Text("\(session.totalRuns) runs")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                    
                    Text("•")
                        .foregroundColor(.apexTextTertiary)
                    
                    Text(formatDuration(session.duration))
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
            }
            
            Spacer()
            
            // Key stats
            HStack(spacing: 16) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatVertical(session.totalVertical))
                        .font(.apexTitleSmall)
                        .fontWeight(.semibold)
                        .foregroundColor(.apexGlacierTeal)
                    
                    Text("vertical")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(session.maxSpeed))")
                        .font(.apexTitleSmall)
                        .fontWeight(.semibold)
                        .foregroundColor(.apexSunsetOrange)
                    
                    Text("km/h")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
            }
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.apexTextTertiary)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.apexSurface)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        )
        .onTapGesture {
            // Navigate to session detail
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    private func formatVertical(_ meters: Double) -> String {
        let feet = meters * 3.28084
        if feet >= 1000 {
            return String(format: "%.1fk", feet / 1000)
        } else {
            return String(format: "%.0f", feet)
        }
    }
}

#Preview("Modern Stat Cards") {
    ScrollView {
        VStack(spacing: 24) {
            ModernHeroStatCard(
                title: "Vertical Drop",
                value: "2,450",
                subtitle: "feet today",
                icon: "mountain.2.fill",
                gradient: Color.mountainSunriseGradient,
                isAnimated: true
            )
            
            HStack(spacing: 16) {
                ModernStatCard(
                    title: "Runs",
                    value: "12",
                    subtitle: "Today",
                    icon: "figure.skiing.downhill",
                    color: .apexAlpineBlue,
                    size: .large
                )
                
                ModernStatCard(
                    title: "Top Speed",
                    value: "68",
                    subtitle: "km/h",
                    icon: "speedometer",
                    color: .apexSunsetOrange,
                    size: .large
                )
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ModernStatCard(
                    title: "Sessions",
                    value: "42",
                    subtitle: "Season",
                    icon: "calendar",
                    color: .apexAlpineBlue,
                    size: .medium
                )
                
                ModernStatCard(
                    title: "Distance",
                    value: "125",
                    subtitle: "km",
                    icon: "point.topleft.down.curvedto.point.bottomright.up",
                    color: .apexGlacierTeal,
                    size: .medium
                )
                
                ModernStatCard(
                    title: "Calories",
                    value: "8.2k",
                    subtitle: "Burned",
                    icon: "flame.fill",
                    color: .apexSunsetOrange,
                    size: .medium
                )
            }
        }
        .padding(20)
    }
    .background(Color.apexBackground)
}
