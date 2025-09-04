import Foundation
import CoreLocation
import CoreMotion
import Combine

class TrackingManager: ObservableObject {
    @Published var isTracking = false
    @Published var currentSession: SkiSession?
    @Published var currentActivity: ActivityType = .unknown
    @Published var currentSpeed: Double = 0.0 // km/h
    @Published var currentElevation: Double = 0.0 // meters
    @Published var sessionStats = SessionStats()
    
    private let locationManager = CLLocationManager()
    private let motionManager = CMMotionManager()
    private let activityManager = CMMotionActivityManager()
    
    private var locations: [CLLocation] = []
    private var currentRun: SkiRun?
    private var currentLift: LiftRide?
    private var lastActivity: CMMotionActivity?
    
    private var cancellables = Set<AnyCancellable>()
    
    // Activity detection parameters
    private let speedThreshold: Double = 5.0 // km/h - minimum speed to be considered moving
    private let liftSpeedThreshold: Double = 15.0 // km/h - maximum speed for lift detection
    private let elevationChangeThreshold: Double = 10.0 // meters - minimum elevation change
    private let activityConfidenceThreshold: Double = 0.6
    
    init() {
        setupLocationManager()
        setupMotionManager()
        setupActivityManager()
    }
    
    // MARK: - Public Methods
    
    func startTracking() {
        guard !isTracking else { return }
        
        isTracking = true
        currentSession = SkiSession(
            date: Date(),
            resort: nil, // Will be detected based on location
            startTime: Date(),
            endTime: nil,
            runs: [],
            lifts: [],
            totalVertical: 0,
            totalDistance: 0,
            maxSpeed: 0,
            averageSpeed: 0,
            caloriesBurned: 0,
            workoutMinutes: 0,
            weatherConditions: nil
        )
        
        startLocationTracking()
        startMotionTracking()
        startActivityTracking()
        
        print("🎿 Started ski tracking session")
    }
    
    func stopTracking() {
        guard isTracking else { return }
        
        isTracking = false
        
        // Finalize current activities
        finalizeCurrentRun()
        finalizeCurrentLift()
        
        // End session
        if var session = currentSession {
            session = SkiSession(
                id: session.id,
                date: session.date,
                resort: session.resort,
                startTime: session.startTime,
                endTime: Date(),
                runs: session.runs,
                lifts: session.lifts,
                totalVertical: session.totalVertical,
                totalDistance: session.totalDistance,
                maxSpeed: session.maxSpeed,
                averageSpeed: session.averageSpeed,
                caloriesBurned: session.caloriesBurned,
                workoutMinutes: Int(Date().timeIntervalSince(session.startTime) / 60),
                weatherConditions: session.weatherConditions
            )
            currentSession = session
        }
        
        stopLocationTracking()
        stopMotionTracking()
        stopActivityTracking()
        
        print("🛑 Stopped ski tracking session")
    }
    
    // MARK: - Private Setup Methods
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 5.0 // 5 meters
    }
    
    private func setupMotionManager() {
        guard motionManager.isDeviceMotionAvailable else {
            print("❌ Device motion not available")
            return
        }
        motionManager.deviceMotionUpdateInterval = 1.0 // 1 second
    }
    
    private func setupActivityManager() {
        guard CMMotionActivityManager.isActivityAvailable() else {
            print("❌ Motion activity not available")
            return
        }
    }
    
    // MARK: - Tracking Methods
    
    private func startLocationTracking() {
        locationManager.startUpdatingLocation()
    }
    
    private func stopLocationTracking() {
        locationManager.stopUpdatingLocation()
    }
    
    private func startMotionTracking() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            guard let motion = motion, error == nil else { return }
            self?.processMotionData(motion)
        }
    }
    
    private func stopMotionTracking() {
        motionManager.stopDeviceMotionUpdates()
    }
    
    private func startActivityTracking() {
        guard CMMotionActivityManager.isActivityAvailable() else { return }
        
        activityManager.startActivityUpdates(to: .main) { [weak self] activity in
            guard let activity = activity else { return }
            self?.processActivityData(activity)
        }
    }
    
    private func stopActivityTracking() {
        activityManager.stopActivityUpdates()
    }
    
    // MARK: - Data Processing
    
    private func processMotionData(_ motion: CMDeviceMotion) {
        // Process accelerometer and gyroscope data for enhanced activity detection
        let acceleration = motion.userAcceleration
        let rotationRate = motion.rotationRate
        
        // Calculate movement intensity
        let accelerationMagnitude = sqrt(
            acceleration.x * acceleration.x +
            acceleration.y * acceleration.y +
            acceleration.z * acceleration.z
        )
        
        // Use motion data to enhance activity classification
        // This helps distinguish between skiing and lift rides
    }
    
    private func processActivityData(_ activity: CMMotionActivity) {
        lastActivity = activity
        
        // Update current activity based on motion activity
        if activity.automotive && activity.confidence.rawValue >= Int(activityConfidenceThreshold * 100) {
            // Likely on a lift (automotive motion at ski resort)
            if currentActivity != .lift {
                transitionToActivity(.lift)
            }
        } else if activity.walking || activity.running {
            // Likely skiing/snowboarding
            if currentActivity != .skiing {
                transitionToActivity(.skiing)
            }
        } else if activity.stationary {
            // Stationary - waiting in line, resting, etc.
            if currentActivity != .stationary {
                transitionToActivity(.stationary)
            }
        }
    }
    
    private func transitionToActivity(_ newActivity: ActivityType) {
        let previousActivity = currentActivity
        currentActivity = newActivity
        
        print("🔄 Activity transition: \(previousActivity.rawValue) → \(newActivity.rawValue)")
        
        switch (previousActivity, newActivity) {
        case (.skiing, .lift):
            finalizeCurrentRun()
            startNewLift()
        case (.lift, .skiing):
            finalizeCurrentLift()
            startNewRun()
        case (.stationary, .skiing):
            startNewRun()
        case (.stationary, .lift):
            startNewLift()
        case (.skiing, .stationary), (.lift, .stationary):
            finalizeCurrentRun()
            finalizeCurrentLift()
        default:
            break
        }
    }
    
    // MARK: - Run and Lift Management
    
    private func startNewRun() {
        guard let location = locations.last else { return }
        
        currentRun = SkiRun(
            sessionId: currentSession?.id ?? UUID(),
            startTime: Date(),
            endTime: Date(), // Will be updated when run ends
            trailName: nil,
            difficulty: .intermediate, // Default, can be detected later
            coordinates: [location.coordinate],
            elevationProfile: [ElevationPoint(
                timestamp: Date(),
                elevation: location.altitude,
                coordinate: location.coordinate
            )],
            speedProfile: [SpeedPoint(
                timestamp: Date(),
                speed: currentSpeed,
                coordinate: location.coordinate
            )],
            verticalDrop: 0,
            distance: 0,
            maxSpeed: currentSpeed,
            averageSpeed: currentSpeed,
            topElevation: location.altitude,
            bottomElevation: location.altitude
        )
        
        print("🎿 Started new ski run")
    }
    
    private func finalizeCurrentRun() {
        guard var run = currentRun else { return }
        
        run = SkiRun(
            id: run.id,
            sessionId: run.sessionId,
            startTime: run.startTime,
            endTime: Date(),
            trailName: run.trailName,
            difficulty: run.difficulty,
            coordinates: run.coordinates,
            elevationProfile: run.elevationProfile,
            speedProfile: run.speedProfile,
            verticalDrop: run.topElevation - run.bottomElevation,
            distance: run.distance,
            maxSpeed: run.maxSpeed,
            averageSpeed: run.averageSpeed,
            topElevation: run.topElevation,
            bottomElevation: run.bottomElevation
        )
        
        // Add to session
        if var session = currentSession {
            var runs = session.runs
            runs.append(run)
            
            currentSession = SkiSession(
                id: session.id,
                date: session.date,
                resort: session.resort,
                startTime: session.startTime,
                endTime: session.endTime,
                runs: runs,
                lifts: session.lifts,
                totalVertical: session.totalVertical + run.verticalDrop,
                totalDistance: session.totalDistance + run.distance,
                maxSpeed: max(session.maxSpeed, run.maxSpeed),
                averageSpeed: session.averageSpeed, // Recalculate
                caloriesBurned: session.caloriesBurned,
                workoutMinutes: session.workoutMinutes,
                weatherConditions: session.weatherConditions
            )
        }
        
        currentRun = nil
        print("✅ Finalized ski run: \(run.distance)m, \(run.verticalDrop)m vertical")
    }
    
    private func startNewLift() {
        guard let location = locations.last else { return }
        
        currentLift = LiftRide(
            sessionId: currentSession?.id ?? UUID(),
            startTime: Date(),
            endTime: Date(), // Will be updated when lift ends
            liftName: nil,
            liftType: .chairlift, // Default
            coordinates: [location.coordinate],
            verticalGain: 0,
            distance: 0,
            bottomElevation: location.altitude,
            topElevation: location.altitude
        )
        
        print("🚡 Started new lift ride")
    }
    
    private func finalizeCurrentLift() {
        guard var lift = currentLift else { return }
        
        lift = LiftRide(
            id: lift.id,
            sessionId: lift.sessionId,
            startTime: lift.startTime,
            endTime: Date(),
            liftName: lift.liftName,
            liftType: lift.liftType,
            coordinates: lift.coordinates,
            verticalGain: lift.topElevation - lift.bottomElevation,
            distance: lift.distance,
            bottomElevation: lift.bottomElevation,
            topElevation: lift.topElevation
        )
        
        // Add to session
        if var session = currentSession {
            var lifts = session.lifts
            lifts.append(lift)
            
            currentSession = SkiSession(
                id: session.id,
                date: session.date,
                resort: session.resort,
                startTime: session.startTime,
                endTime: session.endTime,
                runs: session.runs,
                lifts: lifts,
                totalVertical: session.totalVertical,
                totalDistance: session.totalDistance,
                maxSpeed: session.maxSpeed,
                averageSpeed: session.averageSpeed,
                caloriesBurned: session.caloriesBurned,
                workoutMinutes: session.workoutMinutes,
                weatherConditions: session.weatherConditions
            )
        }
        
        currentLift = nil
        print("✅ Finalized lift ride: \(lift.distance)m, \(lift.verticalGain)m vertical")
    }
}

// MARK: - CLLocationManagerDelegate

extension TrackingManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last, isTracking else { return }
        
        self.locations.append(location)
        
        // Update current stats
        currentSpeed = location.speed >= 0 ? location.speed * 3.6 : 0 // Convert m/s to km/h
        currentElevation = location.altitude
        
        // Update current run or lift with new location data
        updateCurrentActivity(with: location)
        
        // Detect activity based on speed and movement patterns
        detectActivityFromLocation(location)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Location manager error: \(error.localizedDescription)")
    }
    
    private func updateCurrentActivity(with location: CLLocation) {
        if var run = currentRun {
            // Update run data
            var coordinates = run.coordinates
            coordinates.append(location.coordinate)
            
            var elevationProfile = run.elevationProfile
            elevationProfile.append(ElevationPoint(
                timestamp: Date(),
                elevation: location.altitude,
                coordinate: location.coordinate
            ))
            
            var speedProfile = run.speedProfile
            speedProfile.append(SpeedPoint(
                timestamp: Date(),
                speed: currentSpeed,
                coordinate: location.coordinate
            ))
            
            // Calculate distance
            let distance = calculateDistance(coordinates: coordinates)
            
            currentRun = SkiRun(
                id: run.id,
                sessionId: run.sessionId,
                startTime: run.startTime,
                endTime: run.endTime,
                trailName: run.trailName,
                difficulty: run.difficulty,
                coordinates: coordinates,
                elevationProfile: elevationProfile,
                speedProfile: speedProfile,
                verticalDrop: run.verticalDrop,
                distance: distance,
                maxSpeed: max(run.maxSpeed, currentSpeed),
                averageSpeed: calculateAverageSpeed(speedProfile: speedProfile),
                topElevation: max(run.topElevation, location.altitude),
                bottomElevation: min(run.bottomElevation, location.altitude)
            )
        }
        
        if var lift = currentLift {
            // Update lift data
            var coordinates = lift.coordinates
            coordinates.append(location.coordinate)
            
            let distance = calculateDistance(coordinates: coordinates)
            
            currentLift = LiftRide(
                id: lift.id,
                sessionId: lift.sessionId,
                startTime: lift.startTime,
                endTime: lift.endTime,
                liftName: lift.liftName,
                liftType: lift.liftType,
                coordinates: coordinates,
                verticalGain: lift.verticalGain,
                distance: distance,
                bottomElevation: min(lift.bottomElevation, location.altitude),
                topElevation: max(lift.topElevation, location.altitude)
            )
        }
    }
    
    private func detectActivityFromLocation(_ location: CLLocation) {
        // Simple activity detection based on speed
        if currentSpeed > liftSpeedThreshold {
            // Too fast for a lift, probably skiing
            if currentActivity != .skiing {
                transitionToActivity(.skiing)
            }
        } else if currentSpeed > speedThreshold && currentSpeed <= liftSpeedThreshold {
            // Moderate speed - could be lift or slow skiing
            // Use motion data and elevation change to determine
            if currentActivity == .unknown || currentActivity == .stationary {
                // Need more sophisticated detection here
                // For now, assume skiing if moving
                transitionToActivity(.skiing)
            }
        } else {
            // Very slow or stationary
            if currentActivity != .stationary {
                transitionToActivity(.stationary)
            }
        }
    }
    
    private func calculateDistance(coordinates: [CLLocationCoordinate2D]) -> Double {
        guard coordinates.count > 1 else { return 0 }
        
        var totalDistance: Double = 0
        for i in 1..<coordinates.count {
            let location1 = CLLocation(latitude: coordinates[i-1].latitude, longitude: coordinates[i-1].longitude)
            let location2 = CLLocation(latitude: coordinates[i].latitude, longitude: coordinates[i].longitude)
            totalDistance += location1.distance(from: location2)
        }
        
        return totalDistance
    }
    
    private func calculateAverageSpeed(speedProfile: [SpeedPoint]) -> Double {
        guard !speedProfile.isEmpty else { return 0 }
        let totalSpeed = speedProfile.reduce(0) { $0 + $1.speed }
        return totalSpeed / Double(speedProfile.count)
    }
}

// MARK: - Supporting Types

enum ActivityType: String {
    case unknown = "unknown"
    case skiing = "skiing"
    case lift = "lift"
    case stationary = "stationary"
}

struct SessionStats {
    var totalRuns: Int = 0
    var totalVertical: Double = 0 // meters
    var totalDistance: Double = 0 // meters
    var maxSpeed: Double = 0 // km/h
    var averageSpeed: Double = 0 // km/h
    var skiingTime: TimeInterval = 0
    var liftTime: TimeInterval = 0
    var caloriesBurned: Double = 0
}
