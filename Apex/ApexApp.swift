import SwiftUI
import HealthKit
import CoreLocation

@main
struct ApexApp: App {
    @StateObject private var healthManager = HealthManager()
    @StateObject private var locationManager = LocationManager()
    @StateObject private var trackingManager = TrackingManager()
    @StateObject private var dataManager = DataManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthManager)
                .environmentObject(locationManager)
                .environmentObject(trackingManager)
                .environmentObject(dataManager)
                .preferredColorScheme(.dark) // Dark mode primary for snow glare
                .onAppear {
                    setupApp()
                }
        }
    }
    
    private func setupApp() {
        // Request necessary permissions on app launch
        healthManager.requestPermissions()
        locationManager.requestPermissions()
    }
}
