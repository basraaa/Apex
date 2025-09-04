import Foundation
import CoreLocation
import HealthKit

// MARK: - Ski Session Model
struct SkiSession: Codable, Identifiable {
    let id = UUID()
    let date: Date
    let resort: Resort?
    let startTime: Date
    let endTime: Date?
    let runs: [SkiRun]
    let lifts: [LiftRide]
    let totalVertical: Double // meters
    let totalDistance: Double // meters
    let maxSpeed: Double // km/h
    let averageSpeed: Double // km/h
    let caloriesBurned: Double
    let workoutMinutes: Int
    let weatherConditions: WeatherConditions?
    
    var isActive: Bool {
        endTime == nil
    }
    
    var duration: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }
    
    var totalRuns: Int {
        runs.count
    }
    
    var skiingTime: TimeInterval {
        runs.reduce(0) { $0 + $1.duration }
    }
    
    var liftTime: TimeInterval {
        lifts.reduce(0) { $0 + $1.duration }
    }
}

// MARK: - Ski Run Model
struct SkiRun: Codable, Identifiable {
    let id = UUID()
    let sessionId: UUID
    let startTime: Date
    let endTime: Date
    let trailName: String?
    let difficulty: TrailDifficulty
    let coordinates: [CLLocationCoordinate2D]
    let elevationProfile: [ElevationPoint]
    let speedProfile: [SpeedPoint]
    let verticalDrop: Double // meters
    let distance: Double // meters
    let maxSpeed: Double // km/h
    let averageSpeed: Double // km/h
    let topElevation: Double // meters
    let bottomElevation: Double // meters
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
    
    var averageGradient: Double {
        guard distance > 0 else { return 0 }
        return (verticalDrop / distance) * 100
    }
}

// MARK: - Lift Ride Model
struct LiftRide: Codable, Identifiable {
    let id = UUID()
    let sessionId: UUID
    let startTime: Date
    let endTime: Date
    let liftName: String?
    let liftType: LiftType
    let coordinates: [CLLocationCoordinate2D]
    let verticalGain: Double // meters
    let distance: Double // meters
    let bottomElevation: Double // meters
    let topElevation: Double // meters
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
}

// MARK: - Supporting Models
struct ElevationPoint: Codable {
    let timestamp: Date
    let elevation: Double // meters
    let coordinate: CLLocationCoordinate2D
}

struct SpeedPoint: Codable {
    let timestamp: Date
    let speed: Double // km/h
    let coordinate: CLLocationCoordinate2D
}

struct Resort: Codable, Identifiable {
    let id = UUID()
    let name: String
    let location: CLLocationCoordinate2D
    let trailMap: String? // URL to trail map
    let liftStatus: [LiftStatus]
    let trailConditions: [TrailCondition]
    let weatherStation: String?
}

struct LiftStatus: Codable {
    let name: String
    let isOpen: Bool
    let waitTime: Int? // minutes
    let type: LiftType
}

struct TrailCondition: Codable {
    let name: String
    let difficulty: TrailDifficulty
    let isOpen: Bool
    let condition: String // "Groomed", "Powder", "Icy", etc.
}

struct WeatherConditions: Codable {
    let temperature: Double // Celsius
    let windSpeed: Double // km/h
    let windDirection: String
    let visibility: Double // km
    let snowfall: Double // cm in last 24h
    let snowBase: Double // cm
    let condition: String // "Sunny", "Cloudy", "Snowing", etc.
}

// MARK: - Enums
enum TrailDifficulty: String, Codable, CaseIterable {
    case beginner = "green"
    case intermediate = "blue"
    case advanced = "black"
    case expert = "doubleBlack"
    case terrain = "terrain"
    
    var displayName: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        case .expert: return "Expert"
        case .terrain: return "Terrain Park"
        }
    }
    
    var color: String {
        switch self {
        case .beginner: return "green"
        case .intermediate: return "blue"
        case .advanced: return "black"
        case .expert: return "black"
        case .terrain: return "orange"
        }
    }
}

enum LiftType: String, Codable, CaseIterable {
    case chairlift = "chairlift"
    case gondola = "gondola"
    case tBar = "tbar"
    case surfaceLift = "surface"
    case funicular = "funicular"
    case magicCarpet = "carpet"
    
    var displayName: String {
        switch self {
        case .chairlift: return "Chairlift"
        case .gondola: return "Gondola"
        case .tBar: return "T-Bar"
        case .surfaceLift: return "Surface Lift"
        case .funicular: return "Funicular"
        case .magicCarpet: return "Magic Carpet"
        }
    }
}

// MARK: - CLLocationCoordinate2D Codable Extension
extension CLLocationCoordinate2D: Codable {
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(latitude, forKey: .latitude)
        try container.encode(longitude, forKey: .longitude)
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let latitude = try container.decode(Double.self, forKey: .latitude)
        let longitude = try container.decode(Double.self, forKey: .longitude)
        self.init(latitude: latitude, longitude: longitude)
    }
    
    private enum CodingKeys: String, CodingKey {
        case latitude, longitude
    }
}
