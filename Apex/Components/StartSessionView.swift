import SwiftUI
import CoreLocation

struct StartSessionView: View {
    @EnvironmentObject var trackingManager: TrackingManager
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var healthManager: HealthManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedActivity: ActivityChoice = .skiing
    @State private var isStarting = false
    @State private var showingLocationAlert = false
    @State private var showingHealthAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                headerSection
                
                // Current location/resort
                locationSection
                
                // Activity selector
                activitySelectorSection
                
                // Permissions check
                permissionsSection
                
                Spacer()
                
                // Start button
                startButton
            }
            .padding()
            .background(Color.apexBackground.ignoresSafeArea())
            .navigationTitle("Start Session")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.apexAccent)
                }
            }
            .alert("Location Access Required", isPresented: $showingLocationAlert) {
                Button("Settings") {
                    if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsUrl)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Apex needs location access to track your skiing. Please enable location permissions in Settings.")
            }
            .alert("Health Access Recommended", isPresented: $showingHealthAlert) {
                Button("Enable") {
                    healthManager.requestPermissions()
                }
                Button("Skip", role: .cancel) {}
            } message: {
                Text("Connect with Health to track calories burned and sync workout data.")
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "mountain.2.fill")
                .font(.system(size: 60))
                .foregroundColor(.apexAccent)
            
            Text("Ready to hit the slopes?")
                .font(.apexHeadlineMedium)
                .foregroundColor(.apexTextPrimary)
                .multilineTextAlignment(.center)
            
            Text("Apex will automatically track your runs and lifts")
                .font(.apexBodyMedium)
                .foregroundColor(.apexTextSecondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Location Section
    
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location")
                .font(.apexTitleMedium)
                .foregroundColor(.apexTextPrimary)
            
            HStack {
                Image(systemName: locationIcon)
                    .font(.title2)
                    .foregroundColor(locationColor)
                
                VStack(alignment: .leading, spacing: 4) {
                    if let resort = locationManager.currentResort {
                        Text(resort.name)
                            .font(.apexTitleSmall)
                            .foregroundColor(.apexTextPrimary)
                        
                        Text("Resort detected")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexSuccess)
                    } else if locationManager.currentLocation != nil {
                        Text("Location found")
                            .font(.apexTitleSmall)
                            .foregroundColor(.apexTextPrimary)
                        
                        Text("Resort will be detected automatically")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextSecondary)
                    } else {
                        Text("Locating...")
                            .font(.apexTitleSmall)
                            .foregroundColor(.apexTextSecondary)
                        
                        Text("Make sure location services are enabled")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextTertiary)
                    }
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color.apexSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Activity Selector
    
    private var activitySelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Activity")
                .font(.apexTitleMedium)
                .foregroundColor(.apexTextPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(ActivityChoice.allCases, id: \.self) { activity in
                    ActivityChoiceCard(
                        activity: activity,
                        isSelected: selectedActivity == activity
                    ) {
                        selectedActivity = activity
                    }
                }
            }
        }
    }
    
    // MARK: - Permissions Section
    
    private var permissionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Permissions")
                .font(.apexTitleMedium)
                .foregroundColor(.apexTextPrimary)
            
            VStack(spacing: 8) {
                PermissionRow(
                    icon: "location",
                    title: "Location Services",
                    status: locationPermissionStatus,
                    isRequired: true
                ) {
                    if locationManager.authorizationStatus == .denied {
                        showingLocationAlert = true
                    } else {
                        locationManager.requestPermissions()
                    }
                }
                
                PermissionRow(
                    icon: "heart",
                    title: "Health Integration",
                    status: healthPermissionStatus,
                    isRequired: false
                ) {
                    if !healthManager.isAuthorized {
                        showingHealthAlert = true
                    }
                }
                
                PermissionRow(
                    icon: "bell",
                    title: "Motion & Fitness",
                    status: .granted, // Assume granted for demo
                    isRequired: true
                ) {}
            }
        }
    }
    
    // MARK: - Start Button
    
    private var startButton: some View {
        Button(action: startSession) {
            HStack {
                if isStarting {
                    ProgressView()
                        .scaleEffect(0.8)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "play.fill")
                        .font(.title2)
                }
                
                Text(isStarting ? "Starting..." : "Start Tracking")
                    .font(.apexTitleMedium)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                canStartSession ? Color.apexGradient : Color.apexTextTertiary
            )
            .cornerRadius(16)
        }
        .disabled(!canStartSession || isStarting)
    }
    
    // MARK: - Computed Properties
    
    private var locationIcon: String {
        if locationManager.currentResort != nil {
            return "mountain.2.fill"
        } else if locationManager.currentLocation != nil {
            return "location.fill"
        } else {
            return "location.slash"
        }
    }
    
    private var locationColor: Color {
        if locationManager.currentResort != nil {
            return .apexSuccess
        } else if locationManager.currentLocation != nil {
            return .apexAccent
        } else {
            return .apexError
        }
    }
    
    private var locationPermissionStatus: PermissionStatus {
        switch locationManager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            return .granted
        case .denied, .restricted:
            return .denied
        case .notDetermined:
            return .notRequested
        @unknown default:
            return .notRequested
        }
    }
    
    private var healthPermissionStatus: PermissionStatus {
        healthManager.isAuthorized ? .granted : .notRequested
    }
    
    private var canStartSession: Bool {
        locationPermissionStatus == .granted && !isStarting
    }
    
    // MARK: - Actions
    
    private func startSession() {
        isStarting = true
        
        // Start health workout if authorized
        if healthManager.isAuthorized {
            healthManager.startWorkout(activityType: selectedActivity.healthKitType)
        }
        
        // Start tracking
        trackingManager.startTracking()
        
        // Dismiss after short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            dismiss()
        }
    }
}

// MARK: - Activity Choice

enum ActivityChoice: CaseIterable {
    case skiing
    case snowboarding
    
    var title: String {
        switch self {
        case .skiing: return "Skiing"
        case .snowboarding: return "Snowboarding"
        }
    }
    
    var icon: String {
        switch self {
        case .skiing: return "figure.skiing.downhill"
        case .snowboarding: return "figure.snowboarding"
        }
    }
    
    var healthKitType: HKWorkoutActivityType {
        switch self {
        case .skiing: return .downhillSkiing
        case .snowboarding: return .snowboarding
        }
    }
}

// MARK: - Activity Choice Card

struct ActivityChoiceCard: View {
    let activity: ActivityChoice
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: activity.icon)
                    .font(.system(size: 32))
                    .foregroundColor(isSelected ? .apexAccent : .apexTextSecondary)
                
                Text(activity.title)
                    .font(.apexTitleSmall)
                    .foregroundColor(isSelected ? .apexTextPrimary : .apexTextSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.apexAccent.opacity(0.1) : Color.apexSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.apexAccent : Color.clear, lineWidth: 2)
                    )
            )
        }
    }
}

// MARK: - Permission Row

enum PermissionStatus {
    case granted
    case denied
    case notRequested
    
    var icon: String {
        switch self {
        case .granted: return "checkmark.circle.fill"
        case .denied: return "xmark.circle.fill"
        case .notRequested: return "circle"
        }
    }
    
    var color: Color {
        switch self {
        case .granted: return .apexSuccess
        case .denied: return .apexError
        case .notRequested: return .apexTextTertiary
        }
    }
    
    var text: String {
        switch self {
        case .granted: return "Granted"
        case .denied: return "Denied"
        case .notRequested: return "Not requested"
        }
    }
}

struct PermissionRow: View {
    let icon: String
    let title: String
    let status: PermissionStatus
    let isRequired: Bool
    let action: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.apexAccent)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(title)
                        .font(.apexBodyMedium)
                        .foregroundColor(.apexTextPrimary)
                    
                    if isRequired {
                        Text("Required")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexError)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.apexError.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
                
                Text(status.text)
                    .font(.apexLabelSmall)
                    .foregroundColor(status.color)
            }
            
            Spacer()
            
            Button(action: action) {
                Image(systemName: status.icon)
                    .font(.title3)
                    .foregroundColor(status.color)
            }
            .disabled(status == .granted)
        }
        .padding(12)
        .background(Color.apexSurface)
        .cornerRadius(8)
    }
}

#Preview {
    StartSessionView()
        .environmentObject(TrackingManager())
        .environmentObject(LocationManager())
        .environmentObject(HealthManager())
}
