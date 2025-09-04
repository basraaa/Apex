import SwiftUI

struct SocialView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedTab: SocialTab = .feed
    @State private var showingShareSheet = false
    @State private var showingLeaderboards = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab selector
                socialTabSelector
                
                // Content based on selected tab
                TabView(selection: $selectedTab) {
                    feedView
                        .tag(SocialTab.feed)
                    
                    friendsView
                        .tag(SocialTab.friends)
                    
                    challengesView
                        .tag(SocialTab.challenges)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationTitle("Social")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingShareSheet = true }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.apexAccent)
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSessionView()
            }
        }
    }
    
    // MARK: - Tab Selector
    
    private var socialTabSelector: some View {
        HStack(spacing: 0) {
            ForEach(SocialTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 8) {
                        Text(tab.title)
                            .font(.apexTitleSmall)
                            .foregroundColor(selectedTab == tab ? .apexAccent : .apexTextSecondary)
                        
                        Rectangle()
                            .fill(selectedTab == tab ? Color.apexAccent : Color.clear)
                            .frame(height: 2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
        .background(Color.apexSurface)
    }
    
    // MARK: - Feed View
    
    private var feedView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Your recent activity
                recentActivitySection
                
                // Friends' activity feed
                friendsActivitySection
                
                // Community highlights
                communityHighlightsSection
            }
            .padding()
        }
        .background(Color.apexBackground.ignoresSafeArea())
    }
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Your Recent Activity")
                    .sectionHeader()
                
                Spacer()
                
                Button("Share") {
                    showingShareSheet = true
                }
                .foregroundColor(.apexAccent)
                .font(.apexLabelLarge)
            }
            
            if let recentSession = dataManager.sessions.first {
                SocialActivityCard(
                    username: "You",
                    userAvatar: "person.crop.circle.fill",
                    session: recentSession,
                    isCurrentUser: true
                )
            } else {
                EmptyStateView(
                    icon: "mountain.2",
                    title: "No Recent Activity",
                    subtitle: "Start tracking to share your progress!"
                )
            }
        }
    }
    
    private var friendsActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Friends Activity")
                    .sectionHeader()
                
                Spacer()
                
                Button("Find Friends") {
                    // Navigate to friend discovery
                }
                .foregroundColor(.apexAccent)
                .font(.apexLabelLarge)
            }
            
            // Mock friend activities
            ForEach(mockFriendActivities, id: \.id) { activity in
                SocialActivityCard(
                    username: activity.username,
                    userAvatar: activity.avatar,
                    session: activity.session,
                    isCurrentUser: false
                )
            }
        }
    }
    
    private var communityHighlightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Community Highlights")
                .sectionHeader()
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                CommunityHighlightCard(
                    title: "Speed Demon",
                    subtitle: "Top speed this week",
                    value: "87 km/h",
                    username: "@speedster_mike",
                    color: .speedFast
                )
                
                CommunityHighlightCard(
                    title: "Vertical King",
                    subtitle: "Most vertical today",
                    value: "3,240m",
                    username: "@mountain_goat",
                    color: .trailGreen
                )
                
                CommunityHighlightCard(
                    title: "Marathon",
                    subtitle: "Most runs today",
                    value: "42 runs",
                    username: "@endurance_pro",
                    color: .trailBlue
                )
                
                CommunityHighlightCard(
                    title: "Explorer",
                    subtitle: "New resort visited",
                    value: "Aspen",
                    username: "@adventure_seeker",
                    color: .apexAccent
                )
            }
        }
    }
    
    // MARK: - Friends View
    
    private var friendsView: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Friend search
                friendSearchSection
                
                // Friend requests
                friendRequestsSection
                
                // Friends list
                friendsListSection
            }
            .padding()
        }
        .background(Color.apexBackground.ignoresSafeArea())
    }
    
    private var friendSearchSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Find Friends")
                .sectionHeader()
            
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.apexTextTertiary)
                
                TextField("Search by username or email", text: .constant(""))
                    .textFieldStyle(.plain)
            }
            .padding(12)
            .background(Color.apexSurface)
            .cornerRadius(12)
            
            HStack(spacing: 12) {
                Button("Contacts") {
                    // Import from contacts
                }
                .buttonStyle(SecondaryButtonStyle())
                
                Button("QR Code") {
                    // Show QR code scanner
                }
                .buttonStyle(SecondaryButtonStyle())
                
                Spacer()
            }
        }
    }
    
    private var friendRequestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Friend Requests")
                .sectionHeader()
            
            // Mock friend requests
            ForEach(mockFriendRequests, id: \.id) { request in
                FriendRequestCard(request: request)
            }
        }
    }
    
    private var friendsListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Friends")
                .sectionHeader()
            
            // Mock friends list
            ForEach(mockFriends, id: \.id) { friend in
                FriendCard(friend: friend)
            }
        }
    }
    
    // MARK: - Challenges View
    
    private var challengesView: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Active challenges
                activeChallengesSection
                
                // Available challenges
                availableChallengesSection
                
                // Leaderboards
                leaderboardsSection
            }
            .padding()
        }
        .background(Color.apexBackground.ignoresSafeArea())
    }
    
    private var activeChallengesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Active Challenges")
                .sectionHeader()
            
            ForEach(mockActiveChallenges, id: \.id) { challenge in
                ChallengeCard(challenge: challenge, isActive: true)
            }
        }
    }
    
    private var availableChallengesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Available Challenges")
                .sectionHeader()
            
            ForEach(mockAvailableChallenges, id: \.id) { challenge in
                ChallengeCard(challenge: challenge, isActive: false)
            }
        }
    }
    
    private var leaderboardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Leaderboards")
                    .sectionHeader()
                
                Spacer()
                
                Button("View All") {
                    showingLeaderboards = true
                }
                .foregroundColor(.apexAccent)
                .font(.apexLabelLarge)
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                LeaderboardPreviewCard(
                    title: "Weekly Vertical",
                    yourRank: 12,
                    totalParticipants: 156,
                    color: .trailGreen
                )
                
                LeaderboardPreviewCard(
                    title: "Speed Challenge",
                    yourRank: 8,
                    totalParticipants: 89,
                    color: .speedFast
                )
            }
        }
    }
}

// MARK: - Supporting Types

enum SocialTab: CaseIterable {
    case feed
    case friends
    case challenges
    
    var title: String {
        switch self {
        case .feed: return "Feed"
        case .friends: return "Friends"
        case .challenges: return "Challenges"
        }
    }
}

// MARK: - Mock Data

struct FriendActivity: Identifiable {
    let id = UUID()
    let username: String
    let avatar: String
    let session: SkiSession
}

struct FriendRequest: Identifiable {
    let id = UUID()
    let username: String
    let avatar: String
    let mutualFriends: Int
}

struct Friend: Identifiable {
    let id = UUID()
    let username: String
    let avatar: String
    let isOnline: Bool
    let lastSession: Date?
}

struct Challenge: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let target: String
    let progress: Double
    let endDate: Date
    let participants: Int
    let prize: String?
}

// Mock data
private let mockFriendActivities: [FriendActivity] = []
private let mockFriendRequests: [FriendRequest] = []
private let mockFriends: [Friend] = []
private let mockActiveChallenges: [Challenge] = []
private let mockAvailableChallenges: [Challenge] = []

#Preview {
    SocialView()
        .environmentObject(DataManager())
}
