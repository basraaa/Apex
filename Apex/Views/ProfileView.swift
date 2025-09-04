import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var healthManager: HealthManager
    @State private var showingSettings = false
    @State private var showingPremiumUpgrade = false
    @State private var isPremiumUser = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile header
                    profileHeaderSection
                    
                    // Premium status
                    premiumStatusSection
                    
                    // Quick stats overview
                    quickStatsSection
                    
                    // Achievements
                    achievementsSection
                    
                    // Settings and options
                    settingsSection
                }
                .padding()
            }
            .background(Color.apexBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingPremiumUpgrade) {
                PremiumUpgradeView()
            }
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeaderSection: some View {
        VStack(spacing: 16) {
            // Profile picture and basic info
            HStack {
                // Profile picture
                Button(action: {}) {
                    ZStack {
                        Circle()
                            .fill(Color.apexGradient)
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Skier Pro")
                        .font(.apexHeadlineSmall)
                        .foregroundColor(.apexTextPrimary)
                    
                    Text("@skierpro2024")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "location")
                            .font(.caption)
                            .foregroundColor(.apexTextTertiary)
                        
                        Text("Whistler, BC")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextTertiary)
                    }
                }
                
                Spacer()
                
                // Settings button
                Button(action: { showingSettings = true }) {
                    Image(systemName: "gearshape.fill")
                        .font(.title2)
                        .foregroundColor(.apexAccent)
                }
            }
            
            // Member since and level
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Member Since")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                    
                    Text("December 2023")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Skill Level")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.apexAccent)
                        
                        Text("Advanced")
                            .font(.apexLabelMedium)
                            .foregroundColor(.apexTextSecondary)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.apexSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Premium Status
    
    private var premiumStatusSection: some View {
        VStack(spacing: 0) {
            if isPremiumUser {
                // Premium user status
                HStack {
                    Image(systemName: "crown.fill")
                        .font(.title2)
                        .foregroundColor(.yellow)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Apex Premium")
                            .font(.apexTitleMedium)
                            .foregroundColor(.apexTextPrimary)
                        
                        Text("Unlimited features • Expires Dec 2024")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextSecondary)
                    }
                    
                    Spacer()
                    
                    Button("Manage") {
                        showingPremiumUpgrade = true
                    }
                    .foregroundColor(.apexAccent)
                    .font(.apexLabelLarge)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.yellow.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                        )
                )
            } else {
                // Free user - upgrade prompt
                Button(action: { showingPremiumUpgrade = true }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Upgrade to Premium")
                                .font(.apexTitleMedium)
                                .foregroundColor(.white)
                            
                            Text("Unlock 3D replays, advanced analytics & more")
                                .font(.apexLabelMedium)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .padding(16)
                    .background(Color.apexGradient)
                    .cornerRadius(12)
                }
            }
        }
    }
    
    // MARK: - Quick Stats
    
    private var quickStatsSection: some View {
        let totalStats = dataManager.getTotalStats()
        
        return VStack(alignment: .leading, spacing: 16) {
            Text("Your Stats")
                .sectionHeader()
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ProfileStatCard(
                    title: "Sessions",
                    value: "\(totalStats.totalSessions)",
                    icon: "calendar",
                    color: .apexAccent
                )
                
                ProfileStatCard(
                    title: "Total Runs",
                    value: "\(totalStats.totalRuns)",
                    icon: "mountain.2.fill",
                    color: .trailBlue
                )
                
                ProfileStatCard(
                    title: "Vertical",
                    value: formatVertical(totalStats.totalVertical),
                    icon: "arrow.up",
                    color: .trailGreen
                )
            }
        }
    }
    
    // MARK: - Achievements
    
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Achievements")
                    .sectionHeader()
                
                Spacer()
                
                Button("View All") {}
                    .foregroundColor(.apexAccent)
                    .font(.apexLabelLarge)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(mockAchievements, id: \.id) { achievement in
                        AchievementCard(achievement: achievement)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Settings Section
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings & More")
                .sectionHeader()
            
            VStack(spacing: 0) {
                SettingsRow(
                    icon: "person.crop.circle",
                    title: "Edit Profile",
                    action: {}
                )
                
                Divider()
                    .background(Color.apexDivider)
                
                SettingsRow(
                    icon: "bell",
                    title: "Notifications",
                    action: {}
                )
                
                Divider()
                    .background(Color.apexDivider)
                
                SettingsRow(
                    icon: "lock",
                    title: "Privacy",
                    action: {}
                )
                
                Divider()
                    .background(Color.apexDivider)
                
                SettingsRow(
                    icon: "heart",
                    title: "Health & Fitness",
                    action: {}
                )
                
                Divider()
                    .background(Color.apexDivider)
                
                SettingsRow(
                    icon: "square.and.arrow.up",
                    title: "Export Data",
                    action: { exportData() }
                )
                
                Divider()
                    .background(Color.apexDivider)
                
                SettingsRow(
                    icon: "questionmark.circle",
                    title: "Help & Support",
                    action: {}
                )
                
                Divider()
                    .background(Color.apexDivider)
                
                SettingsRow(
                    icon: "info.circle",
                    title: "About Apex",
                    action: {}
                )
            }
            .background(Color.apexSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatVertical(_ meters: Double) -> String {
        let feet = meters * 3.28084
        if feet >= 1000 {
            return String(format: "%.1fk", feet / 1000)
        } else {
            return String(format: "%.0f", feet)
        }
    }
    
    private func exportData() {
        if let data = dataManager.exportData() {
            // Present share sheet with data
            let activityVC = UIActivityViewController(
                activityItems: [data],
                applicationActivities: nil
            )
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController?.present(activityVC, animated: true)
            }
        }
    }
}

// MARK: - Profile Stat Card

struct ProfileStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.apexTitleMedium)
                .fontWeight(.bold)
                .foregroundColor(.apexTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(title)
                .font(.apexLabelSmall)
                .foregroundColor(.apexTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.apexSurface)
        .cornerRadius(12)
    }
}

// MARK: - Achievement Card

struct Achievement: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let isUnlocked: Bool
    let unlockedDate: Date?
    let color: Color
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? achievement.color : Color.apexTextTertiary.opacity(0.3))
                    .frame(width: 50, height: 50)
                
                Image(systemName: achievement.icon)
                    .font(.title2)
                    .foregroundColor(achievement.isUnlocked ? .white : .apexTextTertiary)
            }
            
            Text(achievement.title)
                .font(.apexLabelSmall)
                .fontWeight(.medium)
                .foregroundColor(achievement.isUnlocked ? .apexTextPrimary : .apexTextTertiary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 80)
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.apexAccent)
                    .frame(width: 24, height: 24)
                
                Text(title)
                    .font(.apexBodyLarge)
                    .foregroundColor(.apexTextPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.apexTextTertiary)
            }
            .padding(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Mock Data

private let mockAchievements: [Achievement] = [
    Achievement(
        title: "First Run",
        description: "Complete your first run",
        icon: "flag.fill",
        isUnlocked: true,
        unlockedDate: Date(),
        color: .trailGreen
    ),
    Achievement(
        title: "Speed Demon",
        description: "Reach 60+ km/h",
        icon: "speedometer",
        isUnlocked: true,
        unlockedDate: Date(),
        color: .speedFast
    ),
    Achievement(
        title: "Mountain Climber",
        description: "1000m vertical in a day",
        icon: "mountain.2.fill",
        isUnlocked: false,
        unlockedDate: nil,
        color: .trailBlue
    ),
    Achievement(
        title: "Marathon",
        description: "50 runs in a day",
        icon: "figure.skiing.downhill",
        isUnlocked: false,
        unlockedDate: nil,
        color: .apexAccent
    )
]

#Preview {
    ProfileView()
        .environmentObject(DataManager())
        .environmentObject(HealthManager())
}
