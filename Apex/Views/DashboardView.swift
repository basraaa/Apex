import SwiftUI
import MapKit

struct DashboardView: View {
    @EnvironmentObject var trackingManager: TrackingManager
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var healthManager: HealthManager
    
    @State private var showingStartSession = false
    @State private var currentDate = Date()
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with current session or welcome
                    headerSection
                    
                    // Quick Stats Cards
                    quickStatsSection
                    
                    // Current Session (if tracking)
                    if trackingManager.isTracking {
                        currentSessionSection
                    }
                    
                    // Recent Sessions
                    recentSessionsSection
                    
                    // Today's Weather (if at resort)
                    if locationManager.currentResort != nil {
                        weatherSection
                    }
                    
                    Spacer(minLength: 100) // Extra space at bottom
                }
                .padding(.horizontal)
                .padding(.top)
            }
            .background(Color.apexBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            .onReceive(timer) { _ in
                currentDate = Date()
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            // App branding and date
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("APEX")
                        .font(.apexBrandTitle)
                        .foregroundColor(.apexAccent)
                    
                    Text(currentDate, style: .date)
                        .captionText()
                }
                
                Spacer()
                
                // Profile/Settings button
                Button(action: {}) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.title2)
                        .foregroundColor(.apexAccent)
                }
            }
            
            // Current location/resort
            if let resort = locationManager.currentResort {
                HStack {
                    Image(systemName: "mountain.2.fill")
                        .foregroundColor(.apexAccent)
                    
                    Text(resort.name)
                        .bodyText()
                    
                    Spacer()
                    
                    if trackingManager.isTracking {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 8, height: 8)
                                .scaleEffect(trackingManager.isTracking ? 1.0 : 0.8)
                                .animation(.easeInOut(duration: 1).repeatForever(), value: trackingManager.isTracking)
                            
                            Text("TRACKING")
                                .font(.apexLabelSmall)
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.apexSurface)
                .cornerRadius(12)
            }
            
            // Main action button
            mainActionButton
        }
    }
    
    private var mainActionButton: some View {
        Button(action: {
            if trackingManager.isTracking {
                trackingManager.stopTracking()
            } else {
                showingStartSession = true
            }
        }) {
            HStack {
                Image(systemName: trackingManager.isTracking ? "stop.fill" : "play.fill")
                    .font(.title2)
                
                Text(trackingManager.isTracking ? "End Session" : "Start Tracking")
                    .font(.apexTitleMedium)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                trackingManager.isTracking ? 
                Color.red : Color.apexGradient
            )
            .cornerRadius(16)
        }
        .sheet(isPresented: $showingStartSession) {
            StartSessionView()
        }
    }
    
    // MARK: - Quick Stats Section
    
    private var quickStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Stats")
                .sectionHeader()
            
            let totalStats = dataManager.getTotalStats()
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Total Runs",
                    value: "\(totalStats.totalRuns)",
                    subtitle: "All Time",
                    icon: "mountain.2.fill",
                    color: .trailBlue
                )
                
                StatCard(
                    title: "Vertical",
                    value: formatVertical(totalStats.totalVertical),
                    subtitle: "All Time",
                    icon: "arrow.up",
                    color: .trailGreen
                )
                
                StatCard(
                    title: "Max Speed",
                    value: "\(Int(totalStats.maxSpeed))",
                    subtitle: "km/h",
                    icon: "speedometer",
                    color: .speedFast
                )
                
                StatCard(
                    title: "Sessions",
                    value: "\(totalStats.totalSessions)",
                    subtitle: "Days on Snow",
                    icon: "calendar",
                    color: .apexAccent
                )
            }
        }
    }
    
    // MARK: - Current Session Section
    
    private var currentSessionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Current Session")
                    .sectionHeader()
                
                Spacer()
                
                if let session = trackingManager.currentSession {
                    Text(formatDuration(session.duration))
                        .monoStat()
                        .foregroundColor(.apexAccent)
                }
            }
            
            if let session = trackingManager.currentSession {
                CurrentSessionCard(session: session)
            }
        }
    }
    
    // MARK: - Recent Sessions Section
    
    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Sessions")
                    .sectionHeader()
                
                Spacer()
                
                NavigationLink("See All", destination: StatsView())
                    .foregroundColor(.apexAccent)
                    .font(.apexLabelLarge)
            }
            
            LazyVStack(spacing: 12) {
                ForEach(Array(dataManager.sessions.prefix(3))) { session in
                    SessionRowCard(session: session)
                }
            }
        }
    }
    
    // MARK: - Weather Section
    
    private var weatherSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Conditions")
                .sectionHeader()
            
            WeatherCard()
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatVertical(_ meters: Double) -> String {
        let feet = meters * 3.28084
        if feet >= 1000 {
            return String(format: "%.1fk", feet / 1000) + " ft"
        } else {
            return String(format: "%.0f", feet) + " ft"
        }
    }
    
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
}

#Preview {
    DashboardView()
        .environmentObject(TrackingManager())
        .environmentObject(DataManager())
        .environmentObject(LocationManager())
        .environmentObject(HealthManager())
}
