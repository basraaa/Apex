import SwiftUI
import MapKit

struct MapsView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var trackingManager: TrackingManager
    
    @State private var selectedSession: SkiSession?
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 50.1163, longitude: -122.9574),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @State private var showingReplayControls = false
    @State private var replayProgress: Double = 0.0
    @State private var isReplaying = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Main map
                MapView(
                    region: $mapRegion,
                    session: selectedSession,
                    replayProgress: replayProgress
                )
                .ignoresSafeArea()
                
                // Overlay UI
                VStack {
                    // Header
                    headerView
                    
                    Spacer()
                    
                    // Session selector (bottom sheet style)
                    if !showingReplayControls {
                        sessionSelectorView
                    }
                    
                    // Replay controls
                    if showingReplayControls {
                        replayControlsView
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        HStack {
            Text("Maps")
                .font(.apexHeadlineMedium)
                .foregroundColor(.apexTextPrimary)
            
            Spacer()
            
            // Map type selector
            Button(action: {}) {
                Image(systemName: "map")
                    .font(.title2)
                    .foregroundColor(.apexAccent)
            }
            
            // 3D toggle
            Button(action: {}) {
                Image(systemName: "view.3d")
                    .font(.title2)
                    .foregroundColor(.apexAccent)
            }
        }
        .padding(.horizontal)
        .padding(.top)
        .background(
            LinearGradient(
                colors: [Color.apexBackground, Color.apexBackground.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)
        )
    }
    
    // MARK: - Session Selector
    
    private var sessionSelectorView: some View {
        VStack(spacing: 16) {
            // Handle
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.apexTextTertiary)
                .frame(width: 36, height: 4)
            
            // Current session (if tracking)
            if trackingManager.isTracking, let currentSession = trackingManager.currentSession {
                currentSessionItem(currentSession)
            }
            
            // Recent sessions
            Text("Recent Sessions")
                .font(.apexTitleMedium)
                .foregroundColor(.apexTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(dataManager.sessions.prefix(10))) { session in
                        sessionMapCard(session)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.apexSurface)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: -5)
        )
    }
    
    private func currentSessionItem(_ session: SkiSession) -> some View {
        Button(action: {
            selectedSession = session
            updateMapRegion(for: session)
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                        
                        Text("LIVE SESSION")
                            .font(.apexLabelSmall)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                    
                    Text("\(session.runs.count) runs • \(formatVertical(session.totalVertical))")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
                
                Spacer()
                
                Text("VIEW")
                    .font(.apexLabelMedium)
                    .fontWeight(.semibold)
                    .foregroundColor(.apexAccent)
            }
            .padding()
            .background(Color.apexBackground.opacity(0.5))
            .cornerRadius(12)
        }
    }
    
    private func sessionMapCard(_ session: SkiSession) -> some View {
        Button(action: {
            selectedSession = session
            updateMapRegion(for: session)
            withAnimation(.easeInOut(duration: 0.3)) {
                showingReplayControls = true
            }
        }) {
            VStack(spacing: 8) {
                // Mini map preview
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.apexBackground)
                        .frame(width: 120, height: 80)
                    
                    // Simplified path preview
                    Image(systemName: "map.fill")
                        .font(.title2)
                        .foregroundColor(.apexTextTertiary)
                }
                
                // Session info
                VStack(spacing: 2) {
                    Text(session.date, style: .date)
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextPrimary)
                    
                    Text("\(session.runs.count) runs")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextSecondary)
                }
            }
            .frame(width: 120)
        }
    }
    
    // MARK: - Replay Controls
    
    private var replayControlsView: some View {
        VStack(spacing: 16) {
            // Session info
            if let session = selectedSession {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.date, style: .date)
                            .font(.apexTitleMedium)
                            .foregroundColor(.apexTextPrimary)
                        
                        if let resort = session.resort {
                            Text(resort.name)
                                .font(.apexLabelMedium)
                                .foregroundColor(.apexTextSecondary)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showingReplayControls = false
                            selectedSession = nil
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.apexTextTertiary)
                    }
                }
            }
            
            // Replay progress slider
            VStack(spacing: 8) {
                Slider(value: $replayProgress, in: 0...1) { editing in
                    if !editing && isReplaying {
                        // Resume replay
                    }
                }
                .accentColor(.apexAccent)
                
                HStack {
                    Text("00:00")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                    
                    Spacer()
                    
                    if let session = selectedSession {
                        Text(formatDuration(session.duration))
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextTertiary)
                    }
                }
            }
            
            // Playback controls
            HStack(spacing: 24) {
                Button(action: {
                    replayProgress = 0.0
                }) {
                    Image(systemName: "backward.end.fill")
                        .font(.title2)
                        .foregroundColor(.apexTextSecondary)
                }
                
                Button(action: {
                    isReplaying.toggle()
                }) {
                    Image(systemName: isReplaying ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.apexAccent)
                }
                
                Button(action: {
                    replayProgress = 1.0
                }) {
                    Image(systemName: "forward.end.fill")
                        .font(.title2)
                        .foregroundColor(.apexTextSecondary)
                }
            }
            
            // Speed controls
            HStack(spacing: 16) {
                Text("Speed:")
                    .font(.apexLabelMedium)
                    .foregroundColor(.apexTextSecondary)
                
                ForEach([0.5, 1.0, 2.0, 4.0], id: \.self) { speed in
                    Button(action: {}) {
                        Text("\(speed, specifier: "%.1f")x")
                            .font(.apexLabelMedium)
                            .foregroundColor(speed == 1.0 ? .apexAccent : .apexTextSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(speed == 1.0 ? Color.apexAccent.opacity(0.2) : Color.clear)
                            )
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.apexSurface)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: -5)
        )
    }
    
    // MARK: - Helper Methods
    
    private func updateMapRegion(for session: SkiSession) {
        // Calculate region based on session coordinates
        let allCoordinates = session.runs.flatMap { $0.coordinates } + session.lifts.flatMap { $0.coordinates }
        
        guard !allCoordinates.isEmpty else { return }
        
        let latitudes = allCoordinates.map { $0.latitude }
        let longitudes = allCoordinates.map { $0.longitude }
        
        let minLat = latitudes.min() ?? 0
        let maxLat = latitudes.max() ?? 0
        let minLon = longitudes.min() ?? 0
        let maxLon = longitudes.max() ?? 0
        
        let centerLat = (minLat + maxLat) / 2
        let centerLon = (minLon + maxLon) / 2
        
        let spanLat = (maxLat - minLat) * 1.2 // Add 20% padding
        let spanLon = (maxLon - minLon) * 1.2
        
        mapRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
            span: MKCoordinateSpan(latitudeDelta: max(spanLat, 0.001), longitudeDelta: max(spanLon, 0.001))
        )
    }
    
    private func formatVertical(_ meters: Double) -> String {
        let feet = meters * 3.28084
        if feet >= 1000 {
            return String(format: "%.1fk ft", feet / 1000)
        } else {
            return String(format: "%.0f ft", feet)
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return String(format: "%d:%02d", hours, minutes)
        } else {
            return String(format: "%02d:00", minutes)
        }
    }
}

// MARK: - MapKit Integration

struct MapView: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let session: SkiSession?
    let replayProgress: Double
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.mapType = .satellite
        mapView.showsUserLocation = true
        mapView.userTrackingMode = .none
        
        // Configure for better mountain visibility
        if #available(iOS 16.0, *) {
            mapView.preferredConfiguration = MKStandardMapConfiguration(elevationStyle: .realistic)
        }
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.setRegion(region, animated: true)
        
        // Clear existing overlays
        mapView.removeOverlays(mapView.overlays)
        
        // Add session tracks
        if let session = session {
            addSessionOverlays(to: mapView, session: session)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    private func addSessionOverlays(to mapView: MKMapView, session: SkiSession) {
        // Add run tracks
        for run in session.runs {
            let coordinates = run.coordinates
            if coordinates.count > 1 {
                let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
                polyline.title = "run"
                mapView.addOverlay(polyline)
            }
        }
        
        // Add lift tracks
        for lift in session.lifts {
            let coordinates = lift.coordinates
            if coordinates.count > 1 {
                let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
                polyline.title = "lift"
                mapView.addOverlay(polyline)
            }
        }
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: MapView
        
        init(_ parent: MapView) {
            self.parent = parent
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                
                if polyline.title == "run" {
                    renderer.strokeColor = UIColor.systemBlue
                    renderer.lineWidth = 3.0
                } else if polyline.title == "lift" {
                    renderer.strokeColor = UIColor.systemOrange
                    renderer.lineWidth = 2.0
                    renderer.lineDashPattern = [5, 5]
                }
                
                return renderer
            }
            
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}

#Preview {
    MapsView()
        .environmentObject(DataManager())
        .environmentObject(TrackingManager())
}
