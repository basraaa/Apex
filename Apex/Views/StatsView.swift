import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedTimeframe: Timeframe = .season
    @State private var selectedSeason = Calendar.current.component(.year, from: Date())
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with timeframe selector
                    headerSection
                    
                    // Hero stats
                    heroStatsSection
                    
                    // Performance charts
                    chartsSection
                    
                    // Detailed statistics
                    detailedStatsSection
                    
                    // Session history
                    sessionHistorySection
                }
                .padding(.horizontal)
                .padding(.top)
            }
            .background(Color.apexBackground.ignoresSafeArea())
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Timeframe picker
            Picker("Timeframe", selection: $selectedTimeframe) {
                ForEach(Timeframe.allCases, id: \.self) { timeframe in
                    Text(timeframe.displayName)
                        .tag(timeframe)
                }
            }
            .pickerStyle(.segmented)
            
            // Season picker (if season is selected)
            if selectedTimeframe == .season {
                HStack {
                    Text("Season:")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                    
                    Picker("Season", selection: $selectedSeason) {
                        ForEach(availableSeasons, id: \.self) { year in
                            Text("\(year-1)-\(String(year).suffix(2))")
                                .tag(year)
                        }
                    }
                    .pickerStyle(.menu)
                    .accentColor(.apexAccent)
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Hero Stats Section
    
    private var heroStatsSection: some View {
        let stats = getStatsForTimeframe()
        
        return VStack(spacing: 16) {
            // Primary hero stat
            HeroStatCard(
                title: "Total Vertical",
                value: formatVertical(stats.totalVertical),
                subtitle: selectedTimeframe.displayName,
                icon: "mountain.2.fill",
                gradient: Color.apexGradient
            )
            
            // Secondary stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Runs",
                    value: "\(stats.totalRuns)",
                    subtitle: selectedTimeframe.displayName,
                    icon: "figure.skiing.downhill",
                    color: .trailBlue
                )
                
                StatCard(
                    title: "Max Speed",
                    value: "\(Int(stats.maxSpeed))",
                    subtitle: "km/h",
                    icon: "speedometer",
                    color: .speedColor(for: stats.maxSpeed)
                )
            }
        }
    }
    
    // MARK: - Charts Section
    
    private var chartsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Performance")
                .sectionHeader()
            
            // Runs per session chart
            runsPerSessionChart
            
            // Vertical per month chart (if season view)
            if selectedTimeframe == .season {
                verticalPerMonthChart
            }
            
            // Speed distribution chart
            speedDistributionChart
        }
    }
    
    private var runsPerSessionChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Runs per Session")
                .font(.apexTitleMedium)
                .foregroundColor(.apexTextPrimary)
            
            // Chart placeholder - would use Swift Charts in real implementation
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.apexSurface)
                    .frame(height: 200)
                
                VStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title)
                        .foregroundColor(.apexTextTertiary)
                    
                    Text("Runs per Session Chart")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextTertiary)
                }
            }
        }
    }
    
    private var verticalPerMonthChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Monthly Vertical")
                .font(.apexTitleMedium)
                .foregroundColor(.apexTextPrimary)
            
            // Chart placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.apexSurface)
                    .frame(height: 200)
                
                VStack {
                    Image(systemName: "chart.bar")
                        .font(.title)
                        .foregroundColor(.apexTextTertiary)
                    
                    Text("Monthly Vertical Chart")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextTertiary)
                }
            }
        }
    }
    
    private var speedDistributionChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Speed Distribution")
                .font(.apexTitleMedium)
                .foregroundColor(.apexTextPrimary)
            
            // Chart placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.apexSurface)
                    .frame(height: 200)
                
                VStack {
                    Image(systemName: "chart.pie")
                        .font(.title)
                        .foregroundColor(.apexTextTertiary)
                    
                    Text("Speed Distribution Chart")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextTertiary)
                }
            }
        }
    }
    
    // MARK: - Detailed Stats Section
    
    private var detailedStatsSection: some View {
        let stats = getStatsForTimeframe()
        
        return VStack(alignment: .leading, spacing: 16) {
            Text("Detailed Statistics")
                .sectionHeader()
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                CompactStatCard(
                    title: "Sessions",
                    value: "\(stats.totalSessions)",
                    icon: "calendar",
                    color: .apexAccent
                )
                
                CompactStatCard(
                    title: "Total Time",
                    value: formatTotalTime(stats.totalTime),
                    icon: "clock",
                    color: .apexInfo
                )
                
                CompactStatCard(
                    title: "Distance",
                    value: formatDistance(stats.totalDistance),
                    icon: "point.topleft.down.curvedto.point.bottomright.up",
                    color: .apexSecondary
                )
                
                CompactStatCard(
                    title: "Calories",
                    value: "\(Int(stats.totalCalories))",
                    icon: "flame",
                    color: .apexError
                )
                
                CompactStatCard(
                    title: "Avg Runs/Day",
                    value: String(format: "%.1f", stats.averageRunsPerSession),
                    icon: "chart.line.uptrend.xyaxis",
                    color: .trailGreen
                )
                
                CompactStatCard(
                    title: "Avg Vertical/Day",
                    value: formatVertical(stats.averageVerticalPerSession),
                    icon: "arrow.up.circle",
                    color: .trailBlue
                )
            }
        }
    }
    
    // MARK: - Session History Section
    
    private var sessionHistorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Sessions")
                    .sectionHeader()
                
                Spacer()
                
                Button("View All") {
                    // Navigate to full session list
                }
                .foregroundColor(.apexAccent)
                .font(.apexLabelLarge)
            }
            
            LazyVStack(spacing: 12) {
                ForEach(getSessionsForTimeframe().prefix(5), id: \.id) { session in
                    SessionSummaryCard(session: session)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private var availableSeasons: [Int] {
        let currentYear = Calendar.current.component(.year, from: Date())
        let firstSessionYear = dataManager.sessions.last?.date.year ?? currentYear
        return Array(firstSessionYear...currentYear).reversed()
    }
    
    private func getStatsForTimeframe() -> TotalStats {
        switch selectedTimeframe {
        case .allTime:
            return dataManager.getTotalStats()
        case .season:
            let seasonStats = dataManager.getSeasonStats(year: selectedSeason)
            return TotalStats(
                totalSessions: seasonStats.totalSessions,
                totalRuns: seasonStats.totalRuns,
                totalVertical: seasonStats.totalVertical,
                totalDistance: seasonStats.totalDistance,
                totalTime: seasonStats.totalTime,
                maxSpeed: seasonStats.maxSpeed,
                totalCalories: seasonStats.totalCalories,
                averageRunsPerSession: seasonStats.totalSessions > 0 ? Double(seasonStats.totalRuns) / Double(seasonStats.totalSessions) : 0,
                averageVerticalPerSession: seasonStats.totalSessions > 0 ? seasonStats.totalVertical / Double(seasonStats.totalSessions) : 0
            )
        case .year:
            let startOfYear = Calendar.current.dateInterval(of: .year, for: Date())?.start ?? Date()
            let endOfYear = Calendar.current.dateInterval(of: .year, for: Date())?.end ?? Date()
            let yearSessions = dataManager.getSessionsForDateRange(from: startOfYear, to: endOfYear)
            
            let totalRuns = yearSessions.reduce(0) { $0 + $1.totalRuns }
            let totalVertical = yearSessions.reduce(0) { $0 + $1.totalVertical }
            let totalDistance = yearSessions.reduce(0) { $0 + $1.totalDistance }
            let totalTime = yearSessions.reduce(0) { $0 + $1.duration }
            let maxSpeed = yearSessions.reduce(0) { max($0, $1.maxSpeed) }
            let totalCalories = yearSessions.reduce(0) { $0 + $1.caloriesBurned }
            
            return TotalStats(
                totalSessions: yearSessions.count,
                totalRuns: totalRuns,
                totalVertical: totalVertical,
                totalDistance: totalDistance,
                totalTime: totalTime,
                maxSpeed: maxSpeed,
                totalCalories: totalCalories,
                averageRunsPerSession: yearSessions.count > 0 ? Double(totalRuns) / Double(yearSessions.count) : 0,
                averageVerticalPerSession: yearSessions.count > 0 ? totalVertical / Double(yearSessions.count) : 0
            )
        }
    }
    
    private func getSessionsForTimeframe() -> [SkiSession] {
        switch selectedTimeframe {
        case .allTime:
            return dataManager.sessions
        case .season:
            return dataManager.getSessionsForSeason(year: selectedSeason)
        case .year:
            let startOfYear = Calendar.current.dateInterval(of: .year, for: Date())?.start ?? Date()
            let endOfYear = Calendar.current.dateInterval(of: .year, for: Date())?.end ?? Date()
            return dataManager.getSessionsForDateRange(from: startOfYear, to: endOfYear)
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
    
    private func formatTotalTime(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        if hours >= 24 {
            let days = hours / 24
            return "\(days)d \(hours % 24)h"
        } else {
            return "\(hours)h"
        }
    }
}

// MARK: - Supporting Types

enum Timeframe: CaseIterable {
    case season
    case year
    case allTime
    
    var displayName: String {
        switch self {
        case .season:
            return "Season"
        case .year:
            return "Year"
        case .allTime:
            return "All Time"
        }
    }
}

// MARK: - Date Extensions

extension Date {
    var year: Int {
        Calendar.current.component(.year, from: self)
    }
}

#Preview {
    StatsView()
        .environmentObject(DataManager())
}
