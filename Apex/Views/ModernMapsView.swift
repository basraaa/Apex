import SwiftUI
import MapKit

struct ModernMapsView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var trackingManager: TrackingManager
    
    @State private var selectedSession: SkiSession?
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 50.1163, longitude: -122.9574),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @State private var mapStyle: MapStyle = .satellite
    @State private var showingReplayControls = false
    @State private var replayProgress: Double = 0.0
    @State private var isReplaying = false
    @State private var showingHeatmap = true
    
    var body: some View {
        NavigationView {
            ZStack {
                // Modern map interface
                ModernMapView(
                    region: $mapRegion,
                    mapStyle: mapStyle,
                    session: selectedSession,
                    replayProgress: replayProgress,
                    showingHeatmap: showingHeatmap
                )
                .ignoresSafeArea()
                
                // Overlay UI
                VStack {
                    // Modern header
                    modernHeaderView
                    
                    Spacer()
                    
                    // Session selector or replay controls
                    if showingReplayControls {
                        modernReplayControls
                    } else {
                        modernSessionSelector
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - Modern Header
    
    private var modernHeaderView: some View {
        HStack {
            // Title
            Text("Maps")
                .font(.apexHeadlineMedium)
                .foregroundColor(.apexIcyWhite)
            
            Spacer()
            
            // Control buttons
            HStack(spacing: 12) {
                // Heatmap toggle
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showingHeatmap.toggle()
                    }
                }) {
                    Image(systemName: showingHeatmap ? "thermometer.high" : "thermometer.low")
                        .font(.title3)
                        .foregroundColor(showingHeatmap ? .apexSunsetOrange : .apexIcyWhite)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color.apexSurface.opacity(0.8))
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                        )
                }
                
                // Map style toggle
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        mapStyle = mapStyle == .satellite ? .standard : .satellite
                    }
                }) {
                    Image(systemName: mapStyle == .satellite ? "map" : "globe.americas.fill")
                        .font(.title3)
                        .foregroundColor(.apexGlacierTeal)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color.apexSurface.opacity(0.8))
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                        )
                }
                
                // 3D toggle
                Button(action: {}) {
                    Image(systemName: "view.3d")
                        .font(.title3)
                        .foregroundColor(.apexAlpineBlue)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color.apexSurface.opacity(0.8))
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                        )
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .background(
            LinearGradient(
                colors: [Color.apexBackground.opacity(0.9), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)
            .blur(radius: 20)
        )
    }
    
    // MARK: - Modern Session Selector
    
    private var modernSessionSelector: some View {
        VStack(spacing: 20) {
            // Handle
            RoundedRectangle(cornerRadius: 2.5)
                .fill(Color.apexTextTertiary.opacity(0.5))
                .frame(width: 40, height: 5)
            
            VStack(spacing: 20) {
                // Current session (if tracking)
                if trackingManager.isTracking, let currentSession = trackingManager.currentSession {
                    currentSessionCard(currentSession)
                }
                
                // Recent sessions header
                HStack {
                    Text("Recent Sessions")
                        .font(.apexHeadlineSmall)
                        .foregroundColor(.apexTextPrimary)
                    
                    Spacer()
                    
                    if showingHeatmap {
                        HStack(spacing: 8) {
                            Text("Speed")
                                .font(.apexLabelSmall)
                                .foregroundColor(.apexTextTertiary)
                            
                            // Speed legend
                            HStack(spacing: 2) {
                                Rectangle()
                                    .fill(Color.apexAlpineBlue)
                                    .frame(width: 12, height: 4)
                                
                                Rectangle()
                                    .fill(Color.apexGlacierTeal)
                                    .frame(width: 12, height: 4)
                                
                                Rectangle()
                                    .fill(Color.apexSunsetOrange)
                                    .frame(width: 12, height: 4)
                                
                                Rectangle()
                                    .fill(Color.red)
                                    .frame(width: 12, height: 4)
                            }
                            .cornerRadius(2)
                        }
                    }
                }
                
                // Session cards
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(Array(dataManager.sessions.prefix(10))) { session in
                            modernSessionCard(session)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.apexSurface)
                .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: -8)
        )
    }
    
    private func currentSessionCard(_ session: SkiSession) -> some View {
        Button(action: {
            selectedSession = session
            updateMapRegion(for: session)
        }) {
            HStack(spacing: 16) {
                // Live indicator
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(Color.red.opacity(0.2))
                            .frame(width: 40, height: 40)
                        
                        Circle()
                            .fill(Color.red)
                            .frame(width: 12, height: 12)
                            .scaleEffect(1.0)
                            .animation(.easeInOut(duration: 1).repeatForever(), value: true)
                    }
                    
                    Text("LIVE")
                        .font(.apexLabelSmall)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
                
                // Session info
                VStack(alignment: .leading, spacing: 6) {
                    Text("Current Session")
                        .font(.apexTitleMedium)
                        .foregroundColor(.apexTextPrimary)
                    
                    HStack(spacing: 12) {
                        Text("\(session.runs.count) runs")
                            .font(.apexLabelMedium)
                            .foregroundColor(.apexTextSecondary)
                        
                        Text("•")
                            .foregroundColor(.apexTextTertiary)
                        
                        Text(formatVertical(session.totalVertical))
                            .font(.apexLabelMedium)
                            .foregroundColor(.apexGlacierTeal)
                    }
                }
                
                Spacer()
                
                // View button
                HStack(spacing: 4) {
                    Text("VIEW")
                        .font(.apexLabelMedium)
                        .fontWeight(.semibold)
                        .foregroundColor(.apexGlacierTeal)
                    
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundColor(.apexGlacierTeal)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.apexBackground.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
    
    private func modernSessionCard(_ session: SkiSession) -> some View {
        Button(action: {
            selectedSession = session
            updateMapRegion(for: session)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                showingReplayControls = true
            }
        }) {
            VStack(spacing: 12) {
                // Mini map preview with gradient overlay
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [Color.apexNavy, Color.apexAlpineBlue.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 140, height: 90)
                    
                    // Simplified trail preview
                    VStack(spacing: 4) {
                        Image(systemName: "mountain.2.fill")
                            .font(.title2)
                            .foregroundColor(.apexGlacierTeal.opacity(0.6))
                        
                        // Speed indicator dots
                        HStack(spacing: 2) {
                            Circle()
                                .fill(Color.apexAlpineBlue)
                                .frame(width: 4, height: 4)
                            Circle()
                                .fill(Color.apexGlacierTeal)
                                .frame(width: 4, height: 4)
                            Circle()
                                .fill(Color.apexSunsetOrange)
                                .frame(width: 4, height: 4)
                        }
                    }
                }
                
                // Session details
                VStack(spacing: 6) {
                    Text(session.date, style: .date)
                        .font(.apexTitleSmall)
                        .foregroundColor(.apexTextPrimary)
                    
                    HStack(spacing: 8) {
                        Text("\(session.totalRuns)")
                            .font(.apexLabelMedium)
                            .fontWeight(.semibold)
                            .foregroundColor(.apexGlacierTeal)
                        
                        Text("runs")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextSecondary)
                    }
                    
                    if let resort = session.resort {
                        Text(resort.name)
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextTertiary)
                            .lineLimit(1)
                    }
                }
            }
            .frame(width: 140)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.apexSurface)
                    .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
            )
        }
    }
    
    // MARK: - Modern Replay Controls
    
    private var modernReplayControls: some View {
        VStack(spacing: 24) {
            // Session header
            if let session = selectedSession {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(session.date, style: .date)
                            .font(.apexHeadlineSmall)
                            .foregroundColor(.apexTextPrimary)
                        
                        if let resort = session.resort {
                            HStack(spacing: 6) {
                                Image(systemName: "mountain.2.fill")
                                    .font(.caption)
                                    .foregroundColor(.apexGlacierTeal)
                                
                                Text(resort.name)
                                    .font(.apexLabelMedium)
                                    .foregroundColor(.apexTextSecondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Close button
                    Button(action: {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            showingReplayControls = false
                            selectedSession = nil
                        }
                    }) {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.apexTextSecondary)
                            .frame(width: 32, height: 32)
                            .background(
                                Circle()
                                    .fill(Color.apexBackground.opacity(0.5))
                            )
                    }
                }
            }
            
            // Replay progress
            VStack(spacing: 12) {
                // Custom slider
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Track
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.apexBackground.opacity(0.5))
                            .frame(height: 6)
                        
                        // Progress
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.performanceGradient)
                            .frame(width: geometry.size.width * replayProgress, height: 6)
                        
                        // Thumb
                        Circle()
                            .fill(Color.apexGlacierTeal)
                            .frame(width: 20, height: 20)
                            .shadow(color: .apexGlacierTeal.opacity(0.3), radius: 4, x: 0, y: 2)
                            .offset(x: geometry.size.width * replayProgress - 10)
                    }
                }
                .frame(height: 20)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let progress = max(0, min(1, value.location.x / UIScreen.main.bounds.width))
                            replayProgress = progress
                        }
                )
                
                // Time indicators
                HStack {
                    Text("00:00")
                        .font(.apexMonoSmall)
                        .foregroundColor(.apexTextTertiary)
                    
                    Spacer()
                    
                    if let session = selectedSession {
                        Text(formatDuration(session.duration))
                            .font(.apexMonoSmall)
                            .foregroundColor(.apexTextTertiary)
                    }
                }
            }
            
            // Playback controls
            HStack(spacing: 32) {
                Button(action: { replayProgress = 0.0 }) {
                    Image(systemName: "backward.end.fill")
                        .font(.title2)
                        .foregroundColor(.apexTextSecondary)
                }
                
                Button(action: { isReplaying.toggle() }) {
                    Image(systemName: isReplaying ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.apexGlacierTeal)
                        .frame(width: 56, height: 56)
                        .background(
                            Circle()
                                .fill(Color.apexGlacierTeal.opacity(0.15))
                                .shadow(color: .apexGlacierTeal.opacity(0.2), radius: 8, x: 0, y: 4)
                        )
                }
                
                Button(action: { replayProgress = 1.0 }) {
                    Image(systemName: "forward.end.fill")
                        .font(.title2)
                        .foregroundColor(.apexTextSecondary)
                }
            }
            
            // Speed controls
            HStack(spacing: 16) {
                Text("Playback Speed")
                    .font(.apexLabelMedium)
                    .foregroundColor(.apexTextSecondary)
                
                Spacer()
                
                HStack(spacing: 8) {
                    ForEach([0.5, 1.0, 2.0, 4.0], id: \.self) { speed in
                        Button(action: {}) {
                            Text("\(speed, specifier: "%.1f")x")
                                .font(.apexLabelMedium)
                                .foregroundColor(speed == 1.0 ? .apexGlacierTeal : .apexTextSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(speed == 1.0 ? Color.apexGlacierTeal.opacity(0.15) : Color.clear)
                                )
                        }
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.apexSurface)
                .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: -8)
        )
    }
    
    // MARK: - Helper Methods
    
    private func updateMapRegion(for session: SkiSession) {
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
        
        let spanLat = (maxLat - minLat) * 1.3
        let spanLon = (maxLon - minLon) * 1.3
        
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

// MARK: - Modern Map View

enum MapStyle {
    case standard
    case satellite
}

struct ModernMapView: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let mapStyle: MapStyle
    let session: SkiSession?
    let replayProgress: Double
    let showingHeatmap: Bool
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = true
        mapView.userTrackingMode = .none
        
        // Modern map styling
        if #available(iOS 16.0, *) {
            mapView.preferredConfiguration = MKStandardMapConfiguration(elevationStyle: .realistic)
        }
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        // Update map type
        mapView.mapType = mapStyle == .satellite ? .hybridFlyover : .standard
        
        // Update region
        mapView.setRegion(region, animated: true)
        
        // Clear existing overlays
        mapView.removeOverlays(mapView.overlays)
        
        // Add session tracks with heatmap styling
        if let session = session {
            addModernSessionOverlays(to: mapView, session: session)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    private func addModernSessionOverlays(to mapView: MKMapView, session: SkiSession) {
        // Add run tracks with speed-based coloring
        for run in session.runs {
            let coordinates = run.coordinates
            if coordinates.count > 1 {
                if showingHeatmap {
                    // Create segments based on speed
                    addHeatmapSegments(to: mapView, run: run)
                } else {
                    // Single color track
                    let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
                    polyline.title = "run"
                    mapView.addOverlay(polyline)
                }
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
    
    private func addHeatmapSegments(to mapView: MKMapView, run: SkiRun) {
        let speedPoints = run.speedProfile
        guard speedPoints.count > 1 else { return }
        
        for i in 0..<(speedPoints.count - 1) {
            let startPoint = speedPoints[i]
            let endPoint = speedPoints[i + 1]
            
            let coordinates = [startPoint.coordinate, endPoint.coordinate]
            let polyline = MKPolyline(coordinates: coordinates, count: 2)
            
            // Tag with speed for coloring
            let avgSpeed = (startPoint.speed + endPoint.speed) / 2
            if avgSpeed < 15 {
                polyline.title = "speed_slow"
            } else if avgSpeed < 35 {
                polyline.title = "speed_medium"
            } else if avgSpeed < 60 {
                polyline.title = "speed_fast"
            } else {
                polyline.title = "speed_extreme"
            }
            
            mapView.addOverlay(polyline)
        }
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: ModernMapView
        
        init(_ parent: ModernMapView) {
            self.parent = parent
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                
                switch polyline.title {
                case "run":
                    renderer.strokeColor = UIColor.apexAlpineBlue
                    renderer.lineWidth = 4.0
                case "lift":
                    renderer.strokeColor = UIColor.apexGlacierTeal
                    renderer.lineWidth = 3.0
                    renderer.lineDashPattern = [8, 4]
                case "speed_slow":
                    renderer.strokeColor = UIColor.apexAlpineBlue
                    renderer.lineWidth = 5.0
                case "speed_medium":
                    renderer.strokeColor = UIColor.apexGlacierTeal
                    renderer.lineWidth = 5.0
                case "speed_fast":
                    renderer.strokeColor = UIColor.apexSunsetOrange
                    renderer.lineWidth = 5.0
                case "speed_extreme":
                    renderer.strokeColor = UIColor.red
                    renderer.lineWidth = 5.0
                default:
                    renderer.strokeColor = UIColor.apexAlpineBlue
                    renderer.lineWidth = 4.0
                }
                
                renderer.lineCap = .round
                return renderer
            }
            
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}

#Preview {
    ModernMapsView()
        .environmentObject(DataManager())
        .environmentObject(TrackingManager())
}
