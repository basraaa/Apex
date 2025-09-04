import SwiftUI
import MapKit

struct CurrentSessionCard: View {
    let session: SkiSession
    @EnvironmentObject var trackingManager: TrackingManager
    
    @State private var currentTime = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 16) {
            // Header with session duration
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active Session")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                    
                    Text(formatDuration(currentTime.timeIntervalSince(session.startTime)))
                        .font(.apexDisplayMedium)
                        .fontWeight(.bold)
                        .foregroundColor(.apexAccent)
                }
                
                Spacer()
                
                // Live activity indicator
                VStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                            .scaleEffect(1.0)
                            .animation(.easeInOut(duration: 1).repeatForever(), value: true)
                        
                        Text("LIVE")
                            .font(.apexLabelSmall)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                    
                    Text(trackingManager.currentActivity.rawValue.uppercased())
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
            }
            
            // Current stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                CurrentStatItem(
                    title: "Runs",
                    value: "\(session.runs.count)",
                    icon: "mountain.2.fill",
                    color: .trailBlue
                )
                
                CurrentStatItem(
                    title: "Vertical",
                    value: formatVertical(session.totalVertical),
                    icon: "arrow.up",
                    color: .trailGreen
                )
                
                CurrentStatItem(
                    title: "Speed",
                    value: "\(Int(trackingManager.currentSpeed))",
                    icon: "speedometer",
                    color: .speedColor(for: trackingManager.currentSpeed),
                    subtitle: "km/h"
                )
            }
            
            // Current activity details
            if trackingManager.currentActivity != .stationary {
                currentActivityDetails
            }
            
            // Mini map (if available)
            if !session.runs.isEmpty || !session.lifts.isEmpty {
                miniMapView
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.apexSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.apexAccent.opacity(0.3), lineWidth: 1)
                )
        )
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }
    
    // MARK: - Current Activity Details
    
    private var currentActivityDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: activityIcon)
                    .font(.title3)
                    .foregroundColor(activityColor)
                
                Text(activityTitle)
                    .font(.apexTitleSmall)
                    .fontWeight(.medium)
                    .foregroundColor(.apexTextPrimary)
                
                Spacer()
                
                Text(activityDuration)
                    .font(.apexMonoMedium)
                    .foregroundColor(.apexTextSecondary)
            }
            
            // Activity-specific details
            if trackingManager.currentActivity == .skiing {
                skiingDetails
            } else if trackingManager.currentActivity == .lift {
                liftDetails
            }
        }
        .padding(12)
        .background(Color.apexBackground.opacity(0.5))
        .cornerRadius(12)
    }
    
    private var skiingDetails: some View {
        HStack(spacing: 16) {
            HStack(spacing: 4) {
                Image(systemName: "location")
                    .font(.caption)
                    .foregroundColor(.apexTextTertiary)
                
                Text("\(Int(trackingManager.currentElevation))m")
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextSecondary)
            }
            
            HStack(spacing: 4) {
                Image(systemName: "speedometer")
                    .font(.caption)
                    .foregroundColor(.apexTextTertiary)
                
                Text("\(Int(trackingManager.currentSpeed)) km/h")
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextSecondary)
            }
            
            Spacer()
        }
    }
    
    private var liftDetails: some View {
        HStack(spacing: 16) {
            HStack(spacing: 4) {
                Image(systemName: "arrow.up")
                    .font(.caption)
                    .foregroundColor(.apexTextTertiary)
                
                Text("Ascending")
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextSecondary)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Mini Map
    
    private var miniMapView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's Path")
                .font(.apexLabelMedium)
                .foregroundColor(.apexTextSecondary)
            
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.apexBackground)
                    .frame(height: 120)
                
                // Simplified path visualization
                // This would be replaced with actual MapKit integration
                VStack {
                    Image(systemName: "map")
                        .font(.title)
                        .foregroundColor(.apexTextTertiary)
                    
                    Text("Map View")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
            }
            .onTapGesture {
                // Navigate to full map view
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var activityIcon: String {
        switch trackingManager.currentActivity {
        case .skiing:
            return "figure.skiing.downhill"
        case .lift:
            return "cablecar"
        case .stationary:
            return "pause.circle"
        case .unknown:
            return "questionmark.circle"
        }
    }
    
    private var activityColor: Color {
        switch trackingManager.currentActivity {
        case .skiing:
            return .trailBlue
        case .lift:
            return .apexAccent
        case .stationary:
            return .apexTextTertiary
        case .unknown:
            return .apexTextTertiary
        }
    }
    
    private var activityTitle: String {
        switch trackingManager.currentActivity {
        case .skiing:
            return "Skiing"
        case .lift:
            return "On Lift"
        case .stationary:
            return "Resting"
        case .unknown:
            return "Unknown"
        }
    }
    
    private var activityDuration: String {
        // This would track duration of current activity
        return "2:34"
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
}

// MARK: - Current Stat Item

struct CurrentStatItem: View {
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
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            VStack(spacing: 2) {
                Text(value)
                    .font(.apexTitleMedium)
                    .fontWeight(.bold)
                    .foregroundColor(.apexTextPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                } else {
                    Text(title)
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.apexBackground.opacity(0.5))
        .cornerRadius(12)
    }
}

#Preview {
    let sampleSession = SkiSession(
        date: Date(),
        resort: Resort(
            name: "Whistler Blackcomb",
            location: CLLocationCoordinate2D(latitude: 50.1163, longitude: -122.9574),
            trailMap: nil,
            liftStatus: [],
            trailConditions: [],
            weatherStation: nil
        ),
        startTime: Date().addingTimeInterval(-3600), // 1 hour ago
        endTime: nil,
        runs: [],
        lifts: [],
        totalVertical: 1250.0,
        totalDistance: 8400.0,
        maxSpeed: 62.5,
        averageSpeed: 28.3,
        caloriesBurned: 420.0,
        workoutMinutes: 60,
        weatherConditions: nil
    )
    
    CurrentSessionCard(session: sampleSession)
        .environmentObject(TrackingManager())
        .padding()
        .background(Color.apexBackground)
}
