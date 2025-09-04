import SwiftUI
import MapKit

struct ModernDashboardView: View {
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
                VStack(spacing: 32) {
                    // Header with modern branding
                    modernHeaderSection
                    
                    // Today's Performance - Hero Stats
                    heroPerformanceSection
                    
                    // Current Session (if tracking)
                    if trackingManager.isTracking {
                        liveSessionSection
                    }
                    
                    // Quick Performance Metrics
                    performanceOverviewSection
                    
                    // Recent Activity
                    recentActivitySection
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(Color.apexBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            .onReceive(timer) { _ in
                currentDate = Date()
            }
        }
    }
    
    // MARK: - Modern Header Section
    
    private var modernHeaderSection: some View {
        VStack(spacing: 20) {
            // Top navigation bar
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("APEX")
                        .font(.apexBrandTitle)
                        .foregroundColor(.apexGlacierTeal)
                    
                    Text(currentDate, style: .date)
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
                
                Spacer()
                
                // Location indicator
                if let resort = locationManager.currentResort {
                    HStack(spacing: 8) {
                        Image(systemName: "mountain.2.fill")
                            .font(.caption)
                            .foregroundColor(.apexAlpineBlue)
                        
                        Text(resort.name)
                            .font(.apexLabelMedium)
                            .foregroundColor(.apexTextPrimary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.apexSurface)
                            .overlay(
                                Capsule()
                                    .stroke(Color.apexAlpineBlue.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                
                // Profile button
                Button(action: {}) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.title2)
                        .foregroundColor(.apexGlacierTeal)
                }
            }
            
            // Main action button - Large and prominent
            modernActionButton
        }
    }
    
    private var modernActionButton: some View {
        Button(action: {
            if trackingManager.isTracking {
                trackingManager.stopTracking()
            } else {
                showingStartSession = true
            }
        }) {
            HStack(spacing: 12) {
                Image(systemName: trackingManager.isTracking ? "stop.fill" : "play.fill")
                    .font(.title)
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(trackingManager.isTracking ? "End Session" : "Start Tracking")
                        .font(.apexHeadlineSmall)
                        .foregroundColor(.white)
                    
                    Text(trackingManager.isTracking ? "Tap to finish" : "Hit the slopes!")
                        .font(.apexLabelMedium)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                if trackingManager.isTracking {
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
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(trackingManager.isTracking ? 
                          LinearGradient(colors: [.red.opacity(0.8), .red], startPoint: .topLeading, endPoint: .bottomTrailing) :
                          Color.apexGradient)
                    .shadow(color: trackingManager.isTracking ? .red.opacity(0.3) : .apexGlacierTeal.opacity(0.3), 
                           radius: 12, x: 0, y: 6)
            )
        }
        .sheet(isPresented: $showingStartSession) {
            StartSessionView()
        }
    }
    
    // MARK: - Hero Performance Section
    
    private var heroPerformanceSection: some View {
        let totalStats = dataManager.getTotalStats()
        let todayStats = getTodayStats()
        
        return VStack(alignment: .leading, spacing: 20) {
            Text("Today's Performance")
                .font(.apexHeadlineMedium)
                .foregroundColor(.apexTextPrimary)
            
            // Primary hero stat
            ModernHeroStatCard(
                title: "Vertical Drop",
                value: formatVertical(todayStats.totalVertical),
                subtitle: "Today",
                icon: "mountain.2.fill",
                gradient: Color.mountainSunriseGradient,
                isAnimated: true
            )
            
            // Secondary stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ModernStatCard(
                    title: "Runs",
                    value: "\(todayStats.totalRuns)",
                    subtitle: "Today",
                    icon: "figure.skiing.downhill",
                    color: .apexAlpineBlue,
                    size: .large
                )
                
                ModernStatCard(
                    title: "Top Speed",
                    value: "\(Int(todayStats.maxSpeed))",
                    subtitle: "km/h",
                    icon: "speedometer",
                    color: .apexSunsetOrange,
                    size: .large
                )
            }
        }
    }
    
    // MARK: - Live Session Section
    
    private var liveSessionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Live Session")
                    .font(.apexHeadlineMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Spacer()
                
                if let session = trackingManager.currentSession {
                    Text(formatDuration(currentDate.timeIntervalSince(session.startTime)))
                        .font(.apexMonoLarge)
                        .foregroundColor(.apexGlacierTeal)
                }
            }
            
            if let session = trackingManager.currentSession {
                ModernLiveSessionCard(session: session)
            }
        }
    }
    
    // MARK: - Performance Overview Section
    
    private var performanceOverviewSection: some View {
        let totalStats = dataManager.getTotalStats()
        
        return VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Performance Overview")
                    .font(.apexHeadlineMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to stats
                }
                .font(.apexLabelLarge)
                .foregroundColor(.apexGlacierTeal)
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ModernStatCard(
                    title: "Total Sessions",
                    value: "\(totalStats.totalSessions)",
                    subtitle: "All Time",
                    icon: "calendar",
                    color: .apexAlpineBlue,
                    size: .medium
                )
                
                ModernStatCard(
                    title: "Distance",
                    value: formatDistance(totalStats.totalDistance),
                    subtitle: "All Time",
                    icon: "point.topleft.down.curvedto.point.bottomright.up",
                    color: .apexGlacierTeal,
                    size: .medium
                )
                
                ModernStatCard(
                    title: "Calories",
                    value: "\(Int(totalStats.totalCalories))",
                    subtitle: "Burned",
                    icon: "flame.fill",
                    color: .apexSunsetOrange,
                    size: .medium
                )
            }
        }
    }
    
    // MARK: - Recent Activity Section
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Activity")
                    .font(.apexHeadlineMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Spacer()
                
                NavigationLink("See All", destination: StatsView())
                    .font(.apexLabelLarge)
                    .foregroundColor(.apexGlacierTeal)
            }
            
            LazyVStack(spacing: 12) {
                ForEach(Array(dataManager.sessions.prefix(3))) { session in
                    ModernSessionRowCard(session: session)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getTodayStats() -> TotalStats {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? Date()
        
        let todaySessions = dataManager.sessions.filter { session in
            session.date >= today && session.date < tomorrow
        }
        
        let totalRuns = todaySessions.reduce(0) { $0 + $1.totalRuns }
        let totalVertical = todaySessions.reduce(0) { $0 + $1.totalVertical }
        let totalDistance = todaySessions.reduce(0) { $0 + $1.totalDistance }
        let totalTime = todaySessions.reduce(0) { $0 + $1.duration }
        let maxSpeed = todaySessions.reduce(0) { max($0, $1.maxSpeed) }
        let totalCalories = todaySessions.reduce(0) { $0 + $1.caloriesBurned }
        
        return TotalStats(
            totalSessions: todaySessions.count,
            totalRuns: totalRuns,
            totalVertical: totalVertical,
            totalDistance: totalDistance,
            totalTime: totalTime,
            maxSpeed: maxSpeed,
            totalCalories: totalCalories,
            averageRunsPerSession: todaySessions.count > 0 ? Double(totalRuns) / Double(todaySessions.count) : 0,
            averageVerticalPerSession: todaySessions.count > 0 ? totalVertical / Double(todaySessions.count) : 0
        )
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
    ModernDashboardView()
        .environmentObject(TrackingManager())
        .environmentObject(DataManager())
        .environmentObject(LocationManager())
        .environmentObject(HealthManager())
}
