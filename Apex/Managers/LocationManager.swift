import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject {
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var currentLocation: CLLocation?
    @Published var currentResort: Resort?
    @Published var isLocationServicesEnabled = false
    
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    // Known ski resorts for automatic detection
    private let knownResorts: [Resort] = [
        Resort(
            name: "Whistler Blackcomb",
            location: CLLocationCoordinate2D(latitude: 50.1163, longitude: -122.9574),
            trailMap: nil,
            liftStatus: [],
            trailConditions: [],
            weatherStation: nil
        ),
        Resort(
            name: "Vail",
            location: CLLocationCoordinate2D(latitude: 39.6403, longitude: -106.3742),
            trailMap: nil,
            liftStatus: [],
            trailConditions: [],
            weatherStation: nil
        ),
        Resort(
            name: "Aspen Snowmass",
            location: CLLocationCoordinate2D(latitude: 39.2081, longitude: -106.9456),
            trailMap: nil,
            liftStatus: [],
            trailConditions: [],
            weatherStation: nil
        ),
        Resort(
            name: "Park City",
            location: CLLocationCoordinate2D(latitude: 40.6514, longitude: -111.5079),
            trailMap: nil,
            liftStatus: [],
            trailConditions: [],
            weatherStation: nil
        )
    ]
    
    override init() {
        super.init()
        setupLocationManager()
    }
    
    // MARK: - Public Methods
    
    func requestPermissions() {
        switch authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            // Guide user to settings
            print("❌ Location access denied. Please enable in Settings.")
        case .authorizedWhenInUse:
            // Request always authorization for background tracking
            locationManager.requestAlwaysAuthorization()
        case .authorizedAlways:
            startLocationUpdates()
        @unknown default:
            break
        }
    }
    
    func startLocationUpdates() {
        guard authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse else {
            requestPermissions()
            return
        }
        
        locationManager.startUpdatingLocation()
        
        // Enable significant location changes for background updates
        if CLLocationManager.significantLocationChangeMonitoringAvailable() {
            locationManager.startMonitoringSignificantLocationChanges()
        }
    }
    
    func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
    }
    
    func detectNearbyResort(completion: @escaping (Resort?) -> Void) {
        guard let currentLocation = currentLocation else {
            completion(nil)
            return
        }
        
        // Check if we're near any known resorts
        let nearbyResorts = knownResorts.filter { resort in
            let resortLocation = CLLocation(latitude: resort.location.latitude, longitude: resort.location.longitude)
            let distance = currentLocation.distance(from: resortLocation)
            return distance < 10000 // Within 10km
        }
        
        if let closestResort = nearbyResorts.min(by: { resort1, resort2 in
            let location1 = CLLocation(latitude: resort1.location.latitude, longitude: resort1.location.longitude)
            let location2 = CLLocation(latitude: resort2.location.latitude, longitude: resort2.location.longitude)
            return currentLocation.distance(from: location1) < currentLocation.distance(from: location2)
        }) {
            completion(closestResort)
        } else {
            // Try to detect resort from reverse geocoding
            reverseGeocodeForResort(location: currentLocation, completion: completion)
        }
    }
    
    // MARK: - Private Methods
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10.0 // 10 meters
        
        authorizationStatus = locationManager.authorizationStatus
        isLocationServicesEnabled = CLLocationManager.locationServicesEnabled()
    }
    
    private func reverseGeocodeForResort(location: CLLocation, completion: @escaping (Resort?) -> Void) {
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let placemark = placemarks?.first,
                  error == nil else {
                completion(nil)
                return
            }
            
            // Look for ski resort indicators in the placemark
            let name = placemark.name ?? placemark.locality ?? "Unknown Resort"
            let isLikelyResort = self?.isLikelySkiResort(placemark: placemark) ?? false
            
            if isLikelyResort {
                let resort = Resort(
                    name: name,
                    location: location.coordinate,
                    trailMap: nil,
                    liftStatus: [],
                    trailConditions: [],
                    weatherStation: nil
                )
                completion(resort)
            } else {
                completion(nil)
            }
        }
    }
    
    private func isLikelySkiResort(placemark: CLPlacemark) -> Bool {
        let resortKeywords = ["ski", "resort", "mountain", "alpine", "snow", "lift", "village"]
        let nameText = (placemark.name ?? "").lowercased()
        let localityText = (placemark.locality ?? "").lowercased()
        
        return resortKeywords.contains { keyword in
            nameText.contains(keyword) || localityText.contains(keyword)
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        currentLocation = location
        
        // Detect nearby resort if we don't have one or if we've moved significantly
        if currentResort == nil {
            detectNearbyResort { [weak self] resort in
                DispatchQueue.main.async {
                    self?.currentResort = resort
                    if let resort = resort {
                        print("🏔️ Detected resort: \(resort.name)")
                    }
                }
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Location manager error: \(error.localizedDescription)")
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            isLocationServicesEnabled = true
            startLocationUpdates()
        case .denied, .restricted:
            isLocationServicesEnabled = false
            stopLocationUpdates()
        case .notDetermined:
            // Wait for user decision
            break
        @unknown default:
            break
        }
    }
}
