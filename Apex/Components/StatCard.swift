import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with icon
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Spacer()
                
                // Optional trend indicator
                // Image(systemName: "arrow.up.right")
                //     .font(.caption)
                //     .foregroundColor(.apexSuccess)
            }
            
            // Main value
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.apexDisplaySmall)
                    .fontWeight(.bold)
                    .foregroundColor(.apexTextPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(title)
                    .font(.apexLabelMedium)
                    .foregroundColor(.apexTextSecondary)
                
                Text(subtitle)
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextTertiary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 120)
        .background(Color.apexSurface)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Animated Stat Card

struct AnimatedStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    let animationDelay: Double
    
    @State private var isVisible = false
    
    init(title: String, value: String, subtitle: String, icon: String, color: Color, animationDelay: Double = 0) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.color = color
        self.animationDelay = animationDelay
    }
    
    var body: some View {
        StatCard(title: title, value: value, subtitle: subtitle, icon: icon, color: color)
            .scaleEffect(isVisible ? 1.0 : 0.8)
            .opacity(isVisible ? 1.0 : 0.0)
            .animation(
                .spring(response: 0.6, dampingFraction: 0.8, blendDuration: 0)
                .delay(animationDelay),
                value: isVisible
            )
            .onAppear {
                isVisible = true
            }
    }
}

// MARK: - Large Hero Stat Card

struct HeroStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let gradient: LinearGradient
    
    var body: some View {
        VStack(spacing: 16) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 40, weight: .medium))
                .foregroundColor(.white)
            
            // Value
            VStack(spacing: 8) {
                Text(value)
                    .font(.system(size: 48, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                
                Text(title)
                    .font(.apexTitleLarge)
                    .foregroundColor(.white.opacity(0.9))
                
                Text(subtitle)
                    .font(.apexLabelMedium)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .background(gradient)
        .cornerRadius(20)
        .shadow(color: gradient.stops.first?.color.opacity(0.3) ?? .clear, radius: 20, x: 0, y: 10)
    }
}

// MARK: - Compact Stat Card

struct CompactStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.apexTitleMedium)
                    .fontWeight(.semibold)
                    .foregroundColor(.apexTextPrimary)
                
                Text(title)
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextSecondary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.apexSurface)
        .cornerRadius(12)
    }
}

// MARK: - Progress Stat Card

struct ProgressStatCard: View {
    let title: String
    let value: String
    let progress: Double // 0.0 to 1.0
    let target: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.apexLabelMedium)
                .foregroundColor(.apexTextSecondary)
            
            Text(value)
                .font(.apexDisplaySmall)
                .fontWeight(.bold)
                .foregroundColor(.apexTextPrimary)
            
            // Progress bar
            VStack(alignment: .leading, spacing: 4) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.apexSurface)
                            .frame(height: 6)
                            .cornerRadius(3)
                        
                        Rectangle()
                            .fill(color)
                            .frame(width: geometry.size.width * progress, height: 6)
                            .cornerRadius(3)
                    }
                }
                .frame(height: 6)
                
                HStack {
                    Text("\(Int(progress * 100))%")
                        .font(.apexLabelSmall)
                        .foregroundColor(color)
                    
                    Spacer()
                    
                    Text("Goal: \(target)")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
            }
        }
        .padding(16)
        .background(Color.apexSurface)
        .cornerRadius(16)
    }
}

#Preview("Stat Cards") {
    VStack(spacing: 16) {
        HStack(spacing: 16) {
            StatCard(
                title: "Total Runs",
                value: "127",
                subtitle: "This Season",
                icon: "mountain.2.fill",
                color: .trailBlue
            )
            
            StatCard(
                title: "Vertical",
                value: "45.2k",
                subtitle: "ft",
                icon: "arrow.up",
                color: .trailGreen
            )
        }
        
        HeroStatCard(
            title: "Max Speed",
            value: "78",
            subtitle: "km/h",
            icon: "speedometer",
            gradient: Color.performanceGradient
        )
        
        CompactStatCard(
            title: "Lift Time",
            value: "2h 34m",
            icon: "clock",
            color: .apexAccent
        )
        
        ProgressStatCard(
            title: "Season Goal",
            value: "42",
            progress: 0.68,
            target: "100 runs",
            color: .apexSuccess
        )
    }
    .padding()
    .background(Color.apexBackground)
}
