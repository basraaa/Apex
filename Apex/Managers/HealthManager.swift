import Foundation
import HealthKit
import Combine

class HealthManager: ObservableObject {
    @Published var isAuthorized = false
    @Published var heartRate: Double = 0.0
    @Published var caloriesBurned: Double = 0.0
    @Published var activeEnergyBurned: Double = 0.0
    
    private let healthStore = HKHealthStore()
    private var heartRateQuery: HKAnchoredObjectQuery?
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    
    private let typesToRead: Set<HKObjectType> = [
        HKQuantityType.quantityType(forIdentifier: .heartRate)!,
        HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKQuantityType.quantityType(forIdentifier: .basalEnergyBurned)!,
        HKQuantityType.quantityType(forIdentifier: .distanceDownhillSnowSports)!,
        HKWorkoutType.workoutType()
    ]
    
    private let typesToWrite: Set<HKSampleType> = [
        HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKQuantityType.quantityType(forIdentifier: .distanceDownhillSnowSports)!,
        HKWorkoutType.workoutType()
    ]
    
    init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Public Methods
    
    func requestPermissions() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("❌ HealthKit not available on this device")
            return
        }
        
        healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.isAuthorized = true
                    self?.startHeartRateMonitoring()
                    print("✅ HealthKit authorization granted")
                } else {
                    self?.isAuthorized = false
                    print("❌ HealthKit authorization denied: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }
    }
    
    func startWorkout(activityType: HKWorkoutActivityType = .downhillSkiing) {
        guard isAuthorized else { return }
        
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = activityType
        configuration.locationType = .outdoor
        
        do {
            workoutSession = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()
            
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: configuration
            )
            
            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            
            workoutSession?.startActivity(with: Date())
            workoutBuilder?.beginCollection(withStart: Date()) { success, error in
                if success {
                    print("✅ Started HealthKit workout session")
                } else {
                    print("❌ Failed to start workout collection: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        } catch {
            print("❌ Failed to start workout session: \(error.localizedDescription)")
        }
    }
    
    func endWorkout() {
        guard let workoutSession = workoutSession,
              let workoutBuilder = workoutBuilder else { return }
        
        workoutSession.end()
        workoutBuilder.endCollection(withEnd: Date()) { success, error in
            if success {
                workoutBuilder.finishWorkout { workout, error in
                    if let workout = workout {
                        print("✅ Saved workout to HealthKit: \(workout)")
                    } else {
                        print("❌ Failed to save workout: \(error?.localizedDescription ?? "Unknown error")")
                    }
                }
            } else {
                print("❌ Failed to end workout collection: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
        
        self.workoutSession = nil
        self.workoutBuilder = nil
    }
    
    func saveSkiSession(_ session: SkiSession) {
        guard isAuthorized else { return }
        
        let workout = HKWorkout(
            activityType: .downhillSkiing,
            start: session.startTime,
            end: session.endTime ?? Date(),
            duration: session.duration,
            totalEnergyBurned: HKQuantity(unit: .kilocalorie(), doubleValue: session.caloriesBurned),
            totalDistance: HKQuantity(unit: .meter(), doubleValue: session.totalDistance),
            metadata: [
                HKMetadataKeyWorkoutBrandName: "Apex",
                "TotalRuns": session.totalRuns,
                "TotalVertical": session.totalVertical,
                "MaxSpeed": session.maxSpeed,
                "Resort": session.resort?.name ?? "Unknown"
            ]
        )
        
        healthStore.save(workout) { success, error in
            if success {
                print("✅ Saved ski session to HealthKit")
            } else {
                print("❌ Failed to save ski session: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
        
        // Save additional metrics
        saveDistanceDownhillSnowSports(session.totalDistance, start: session.startTime, end: session.endTime ?? Date())
    }
    
    func getRecentWorkouts(completion: @escaping ([HKWorkout]) -> Void) {
        guard isAuthorized else {
            completion([])
            return
        }
        
        let workoutType = HKWorkoutType.workoutType()
        let predicate = HKQuery.predicateForWorkouts(with: .downhillSkiing)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(
            sampleType: workoutType,
            predicate: predicate,
            limit: 50,
            sortDescriptors: [sortDescriptor]
        ) { query, samples, error in
            DispatchQueue.main.async {
                if let workouts = samples as? [HKWorkout] {
                    completion(workouts)
                } else {
                    print("❌ Failed to fetch workouts: \(error?.localizedDescription ?? "Unknown error")")
                    completion([])
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - Private Methods
    
    private func checkAuthorizationStatus() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        
        let status = healthStore.authorizationStatus(for: HKWorkoutType.workoutType())
        isAuthorized = (status == .sharingAuthorized)
    }
    
    private func startHeartRateMonitoring() {
        guard isAuthorized else { return }
        
        let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
        let predicate = HKQuery.predicateForSamples(withStart: Date(), end: nil, options: .strictEndDate)
        
        heartRateQuery = HKAnchoredObjectQuery(
            type: heartRateType,
            predicate: predicate,
            anchor: nil,
            limit: HKObjectQueryNoLimit
        ) { [weak self] query, samples, deletedObjects, anchor, error in
            if let samples = samples as? [HKQuantitySample] {
                DispatchQueue.main.async {
                    if let latestSample = samples.last {
                        self?.heartRate = latestSample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                    }
                }
            }
        }
        
        heartRateQuery?.updateHandler = { [weak self] query, samples, deletedObjects, anchor, error in
            if let samples = samples as? [HKQuantitySample] {
                DispatchQueue.main.async {
                    if let latestSample = samples.last {
                        self?.heartRate = latestSample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                    }
                }
            }
        }
        
        if let query = heartRateQuery {
            healthStore.execute(query)
        }
    }
    
    private func saveDistanceDownhillSnowSports(_ distance: Double, start: Date, end: Date) {
        guard let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceDownhillSnowSports) else { return }
        
        let quantity = HKQuantity(unit: .meter(), doubleValue: distance)
        let sample = HKQuantitySample(
            type: distanceType,
            quantity: quantity,
            start: start,
            end: end
        )
        
        healthStore.save(sample) { success, error in
            if success {
                print("✅ Saved downhill snow sports distance to HealthKit")
            } else {
                print("❌ Failed to save distance: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
    }
}

// MARK: - HKWorkoutSessionDelegate

extension HealthManager: HKWorkoutSessionDelegate {
    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        switch toState {
        case .running:
            print("✅ Workout session started")
        case .ended:
            print("✅ Workout session ended")
        case .paused:
            print("⏸️ Workout session paused")
        default:
            break
        }
    }
    
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("❌ Workout session failed: \(error.localizedDescription)")
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension HealthManager: HKLiveWorkoutBuilderDelegate {
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType else { continue }
            
            let statistics = workoutBuilder.statistics(for: quantityType)
            
            DispatchQueue.main.async { [weak self] in
                switch quantityType {
                case HKQuantityType.quantityType(forIdentifier: .heartRate):
                    if let heartRate = statistics?.mostRecentQuantity()?.doubleValue(for: HKUnit.count().unitDivided(by: .minute())) {
                        self?.heartRate = heartRate
                    }
                case HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned):
                    if let calories = statistics?.sumQuantity()?.doubleValue(for: .kilocalorie()) {
                        self?.activeEnergyBurned = calories
                        self?.caloriesBurned = calories
                    }
                default:
                    break
                }
            }
        }
    }
    
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // Handle workout events if needed
    }
}
