import SwiftUI

struct ContentView: View {
    @EnvironmentObject var trackingManager: TrackingManager
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Main Dashboard
            ModernDashboardView()
                .tabItem {
                    Image(systemName: "mountain.2.fill")
                    Text("Dashboard")
                }
                .tag(0)
            
            // Maps & Replays
            ModernMapsView()
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Maps")
                }
                .tag(1)
            
            // Statistics
            StatsView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Stats")
                }
                .tag(2)
            
            // Social
            SocialView()
                .tabItem {
                    Image(systemName: "person.2.fill")
                    Text("Social")
                }
                .tag(3)
            
            // Profile & Settings
            ProfileView()
                .tabItem {
                    Image(systemName: "person.crop.circle.fill")
                    Text("Profile")
                }
                .tag(4)
        }
        .accentColor(.apexAccent)
        .onAppear {
            setupTabBarAppearance()
        }
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.black
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
        .environmentObject(TrackingManager())
        .environmentObject(DataManager())
        .environmentObject(HealthManager())
        .environmentObject(LocationManager())
}
