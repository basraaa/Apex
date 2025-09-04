import SwiftUI
import MapKit

struct SessionRowCard: View {
    let session: SkiSession
    
    var body: some View {
        HStack(spacing: 16) {
            // Date and resort info
            VStack(alignment: .leading, spacing: 4) {
                Text(session.date, style: .date)
                    .font(.apexTitleSmall)
                    .fontWeight(.medium)
                    .foregroundColor(.apexTextPrimary)
                
                if let resort = session.resort {
                    Text(resort.name)
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                } else {
                    Text("Unknown Resort")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextTertiary)
                }
                
                // Duration
                Text(formatDuration(session.duration))
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextTertiary)
            }
            
            Spacer()
            
            // Key stats
            HStack(spacing: 20) {
                StatPill(
                    value: "\(session.totalRuns)",
                    label: "runs",
                    color: .trailBlue
                )
                
                StatPill(
                    value: formatVertical(session.totalVertical),
                    label: "vertical",
                    color: .trailGreen
                )
                
                StatPill(
                    value: "\(Int(session.maxSpeed))",
                    label: "km/h",
                    color: .speedColor(for: session.maxSpeed)
                )
            }
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.apexTextTertiary)
        }
        .padding(16)
        .background(Color.apexSurface)
        .cornerRadius(12)
        .onTapGesture {
            // Navigate to session detail
        }
    }
    
    // MARK: - Helper Methods
    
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

// MARK: - Stat Pill Component

struct StatPill: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.apexTitleSmall)
                .fontWeight(.semibold)
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(label)
                .font(.apexLabelSmall)
                .foregroundColor(.apexTextTertiary)
        }
    }
}

// MARK: - Session Summary Card (Expanded Version)

struct SessionSummaryCard: View {
    let session: SkiSession
    @State private var showingDetails = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.date, style: .date)
                        .font(.apexTitleLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(.apexTextPrimary)
                    
                    if let resort = session.resort {
                        HStack(spacing: 4) {
                            Image(systemName: "mountain.2.fill")
                                .font(.caption)
                                .foregroundColor(.apexAccent)
                            
                            Text(resort.name)
                                .font(.apexLabelMedium)
                                .foregroundColor(.apexTextSecondary)
                        }
                    }
                }
                
                Spacer()
                
                // Weather icon (if available)
                if let weather = session.weatherConditions {
                    VStack(spacing: 4) {
                        Image(systemName: weatherIcon(for: weather.condition))
                            .font(.title2)
                            .foregroundColor(.apexAccent)
                        
                        Text("\(Int(weather.temperature))°")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextSecondary)
                    }
                }
            }
            
            // Main stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                CompactStatItem(
                    title: "Duration",
                    value: formatDuration(session.duration),
                    icon: "clock",
                    color: .apexAccent
                )
                
                CompactStatItem(
                    title: "Runs",
                    value: "\(session.totalRuns)",
                    icon: "mountain.2.fill",
                    color: .trailBlue
                )
                
                CompactStatItem(
                    title: "Vertical",
                    value: formatVertical(session.totalVertical),
                    icon: "arrow.up",
                    color: .trailGreen
                )
                
                CompactStatItem(
                    title: "Max Speed",
                    value: "\(Int(session.maxSpeed))",
                    icon: "speedometer",
                    color: .speedColor(for: session.maxSpeed)
                )
            }
            
            // Additional stats (expandable)
            if showingDetails {
                additionalStats
            }
            
            // Toggle details button
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showingDetails.toggle()
                }
            }) {
                HStack(spacing: 4) {
                    Text(showingDetails ? "Show Less" : "Show More")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexAccent)
                    
                    Image(systemName: showingDetails ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.apexAccent)
                }
            }
        }
        .padding(20)
        .background(Color.apexSurface)
        .cornerRadius(16)
    }
    
    private var additionalStats: some View {
        VStack(spacing: 12) {
            Divider()
                .background(Color.apexDivider)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                CompactStatItem(
                    title: "Avg Speed",
                    value: "\(Int(session.averageSpeed))",
                    icon: "gauge.medium",
                    color: .apexTextSecondary
                )
                
                CompactStatItem(
                    title: "Distance",
                    value: formatDistance(session.totalDistance),
                    icon: "point.topleft.down.curvedto.point.bottomright.up",
                    color: .apexTextSecondary
                )
                
                CompactStatItem(
                    title: "Calories",
                    value: "\(Int(session.caloriesBurned))",
                    icon: "flame",
                    color: .apexError
                )
            }
        }
    }
    
    // MARK: - Helper Methods
    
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
    
    private func formatDistance(_ meters: Double) -> String {
        let km = meters / 1000
        return String(format: "%.1f km", km)
    }
    
    private func weatherIcon(for condition: String) -> String {
        switch condition.lowercased() {
        case "sunny", "clear":
            return "sun.max"
        case "cloudy", "overcast":
            return "cloud"
        case "snowing", "snow":
            return "snow"
        case "windy":
            return "wind"
        default:
            return "cloud.sun"
        }
    }
}

// MARK: - Compact Stat Item

struct CompactStatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.apexTitleSmall)
                .fontWeight(.semibold)
                .foregroundColor(.apexTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(title)
                .font(.apexLabelSmall)
                .foregroundColor(.apexTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview("Session Row Card") {
    let sampleSession = SkiSession(
        date: Date().addingTimeInterval(-86400), // Yesterday
        resort: Resort(
            name: "Whistler Blackcomb",
            location: CLLocationCoordinate2D(latitude: 50.1163, longitude: -122.9574),
            trailMap: nil,
            liftStatus: [],
            trailConditions: [],
            weatherStation: nil
        ),
        startTime: Date().addingTimeInterval(-90000),
        endTime: Date().addingTimeInterval(-75600),
        runs: [],
        lifts: [],
        totalVertical: 2750.0,
        totalDistance: 15400.0,
        maxSpeed: 68.2,
        averageSpeed: 32.1,
        caloriesBurned: 680.0,
        workoutMinutes: 240,
        weatherConditions: WeatherConditions(
            temperature: -8.0,
            windSpeed: 15.0,
            windDirection: "NW",
            visibility: 10.0,
            snowfall: 5.0,
            snowBase: 180.0,
            condition: "Snowing"
        )
    )
    
    VStack(spacing: 16) {
        SessionRowCard(session: sampleSession)
        
        SessionSummaryCard(session: sampleSession)
    }
    .padding()
    .background(Color.apexBackground)
}
