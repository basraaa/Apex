import Foundation
import Combine

class DataManager: ObservableObject {
    @Published var sessions: [SkiSession] = []
    @Published var isLoading = false
    @Published var error: DataError?
    
    private let userDefaults = UserDefaults.standard
    private let sessionsKey = "apex_ski_sessions"
    private var cancellables = Set<AnyCancellable>()
    
    // Cloud sync properties (for future implementation)
    private var cloudSyncEnabled = false
    private var lastSyncDate: Date?
    
    init() {
        loadSessions()
    }
    
    // MARK: - Public Methods
    
    func saveSession(_ session: SkiSession) {
        // Add or update session
        if let index = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[index] = session
        } else {
            sessions.append(session)
        }
        
        // Sort by date (newest first)
        sessions.sort { $0.date > $1.date }
        
        // Persist to local storage
        persistSessions()
        
        print("💾 Saved session: \(session.totalRuns) runs, \(session.totalVertical)m vertical")
    }
    
    func deleteSession(_ session: SkiSession) {
        sessions.removeAll { $0.id == session.id }
        persistSessions()
        
        print("🗑️ Deleted session: \(session.id)")
    }
    
    func getSessionsForDateRange(from startDate: Date, to endDate: Date) -> [SkiSession] {
        return sessions.filter { session in
            session.date >= startDate && session.date <= endDate
        }
    }
    
    func getSessionsForSeason(year: Int) -> [SkiSession] {
        let calendar = Calendar.current
        let seasonStart = calendar.date(from: DateComponents(year: year - 1, month: 11, day: 1)) ?? Date()
        let seasonEnd = calendar.date(from: DateComponents(year: year, month: 4, day: 30)) ?? Date()
        
        return getSessionsForDateRange(from: seasonStart, to: seasonEnd)
    }
    
    func getTotalStats() -> TotalStats {
        let totalSessions = sessions.count
        let totalRuns = sessions.reduce(0) { $0 + $1.totalRuns }
        let totalVertical = sessions.reduce(0) { $0 + $1.totalVertical }
        let totalDistance = sessions.reduce(0) { $0 + $1.totalDistance }
        let totalTime = sessions.reduce(0) { $0 + $1.duration }
        let maxSpeed = sessions.reduce(0) { max($0, $1.maxSpeed) }
        let totalCalories = sessions.reduce(0) { $0 + $1.caloriesBurned }
        
        let avgRunsPerSession = totalSessions > 0 ? Double(totalRuns) / Double(totalSessions) : 0
        let avgVerticalPerSession = totalSessions > 0 ? totalVertical / Double(totalSessions) : 0
        
        return TotalStats(
            totalSessions: totalSessions,
            totalRuns: totalRuns,
            totalVertical: totalVertical,
            totalDistance: totalDistance,
            totalTime: totalTime,
            maxSpeed: maxSpeed,
            totalCalories: totalCalories,
            averageRunsPerSession: avgRunsPerSession,
            averageVerticalPerSession: avgVerticalPerSession
        )
    }
    
    func getSeasonStats(year: Int) -> SeasonStats {
        let seasonSessions = getSessionsForSeason(year: year)
        
        let totalSessions = seasonSessions.count
        let totalRuns = seasonSessions.reduce(0) { $0 + $1.totalRuns }
        let totalVertical = seasonSessions.reduce(0) { $0 + $1.totalVertical }
        let totalDistance = seasonSessions.reduce(0) { $0 + $1.totalDistance }
        let totalTime = seasonSessions.reduce(0) { $0 + $1.duration }
        let maxSpeed = seasonSessions.reduce(0) { max($0, $1.maxSpeed) }
        let totalCalories = seasonSessions.reduce(0) { $0 + $1.caloriesBurned }
        
        // Calculate resort distribution
        let resortCounts = Dictionary(grouping: seasonSessions.compactMap { $0.resort?.name }) { $0 }
            .mapValues { $0.count }
        let favoriteResort = resortCounts.max { $0.value < $1.value }?.key
        
        // Calculate monthly distribution
        let monthlyStats = calculateMonthlyStats(sessions: seasonSessions)
        
        return SeasonStats(
            year: year,
            totalSessions: totalSessions,
            totalRuns: totalRuns,
            totalVertical: totalVertical,
            totalDistance: totalDistance,
            totalTime: totalTime,
            maxSpeed: maxSpeed,
            totalCalories: totalCalories,
            favoriteResort: favoriteResort,
            resortDistribution: resortCounts,
            monthlyStats: monthlyStats
        )
    }
    
    func exportData() -> Data? {
        do {
            let exportData = ExportData(
                sessions: sessions,
                exportDate: Date(),
                version: "1.0"
            )
            return try JSONEncoder().encode(exportData)
        } catch {
            self.error = .exportFailed(error)
            return nil
        }
    }
    
    func importData(_ data: Data) {
        do {
            let importData = try JSONDecoder().decode(ExportData.self, from: data)
            
            // Merge imported sessions with existing ones
            for session in importData.sessions {
                if !sessions.contains(where: { $0.id == session.id }) {
                    sessions.append(session)
                }
            }
            
            // Sort by date
            sessions.sort { $0.date > $1.date }
            
            persistSessions()
            
            print("📥 Imported \(importData.sessions.count) sessions")
        } catch {
            self.error = .importFailed(error)
        }
    }
    
    // MARK: - Private Methods
    
    private func loadSessions() {
        isLoading = true
        
        if let data = userDefaults.data(forKey: sessionsKey) {
            do {
                sessions = try JSONDecoder().decode([SkiSession].self, from: data)
                print("📱 Loaded \(sessions.count) sessions from local storage")
            } catch {
                print("❌ Failed to decode sessions: \(error)")
                self.error = .loadFailed(error)
                sessions = []
            }
        }
        
        isLoading = false
    }
    
    private func persistSessions() {
        do {
            let data = try JSONEncoder().encode(sessions)
            userDefaults.set(data, forKey: sessionsKey)
            print("💾 Persisted \(sessions.count) sessions to local storage")
        } catch {
            print("❌ Failed to encode sessions: \(error)")
            self.error = .saveFailed(error)
        }
    }
    
    private func calculateMonthlyStats(sessions: [SkiSession]) -> [MonthlyStats] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: sessions) { session in
            calendar.component(.month, from: session.date)
        }
        
        return grouped.map { month, monthlySessions in
            MonthlyStats(
                month: month,
                sessions: monthlySessions.count,
                runs: monthlySessions.reduce(0) { $0 + $1.totalRuns },
                vertical: monthlySessions.reduce(0) { $0 + $1.totalVertical },
                distance: monthlySessions.reduce(0) { $0 + $1.totalDistance }
            )
        }.sorted { $0.month < $1.month }
    }
    
    // MARK: - Cloud Sync (Future Implementation)
    
    private func syncWithCloud() {
        // TODO: Implement cloud sync
        // This would sync with a backend service for cross-device access
        // and social features
    }
}

// MARK: - Supporting Types

struct TotalStats {
    let totalSessions: Int
    let totalRuns: Int
    let totalVertical: Double // meters
    let totalDistance: Double // meters
    let totalTime: TimeInterval // seconds
    let maxSpeed: Double // km/h
    let totalCalories: Double
    let averageRunsPerSession: Double
    let averageVerticalPerSession: Double // meters
}

struct SeasonStats {
    let year: Int
    let totalSessions: Int
    let totalRuns: Int
    let totalVertical: Double // meters
    let totalDistance: Double // meters
    let totalTime: TimeInterval // seconds
    let maxSpeed: Double // km/h
    let totalCalories: Double
    let favoriteResort: String?
    let resortDistribution: [String: Int]
    let monthlyStats: [MonthlyStats]
}

struct MonthlyStats {
    let month: Int
    let sessions: Int
    let runs: Int
    let vertical: Double // meters
    let distance: Double // meters
}

struct ExportData: Codable {
    let sessions: [SkiSession]
    let exportDate: Date
    let version: String
}

enum DataError: LocalizedError {
    case loadFailed(Error)
    case saveFailed(Error)
    case exportFailed(Error)
    case importFailed(Error)
    case syncFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .loadFailed(let error):
            return "Failed to load data: \(error.localizedDescription)"
        case .saveFailed(let error):
            return "Failed to save data: \(error.localizedDescription)"
        case .exportFailed(let error):
            return "Failed to export data: \(error.localizedDescription)"
        case .importFailed(let error):
            return "Failed to import data: \(error.localizedDescription)"
        case .syncFailed(let error):
            return "Failed to sync data: \(error.localizedDescription)"
        }
    }
}
