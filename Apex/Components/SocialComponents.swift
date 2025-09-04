import SwiftUI
import MapKit

// MARK: - Social Activity Card

struct SocialActivityCard: View {
    let username: String
    let userAvatar: String
    let session: SkiSession
    let isCurrentUser: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // User header
            HStack {
                Image(systemName: userAvatar)
                    .font(.title2)
                    .foregroundColor(.apexAccent)
                    .frame(width: 40, height: 40)
                    .background(Color.apexSurface)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(username)
                        .font(.apexTitleSmall)
                        .fontWeight(.medium)
                        .foregroundColor(.apexTextPrimary)
                    
                    Text(formatTimeAgo(session.date))
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
                
                Spacer()
                
                if isCurrentUser {
                    Button("Share") {
                        // Share functionality
                    }
                    .foregroundColor(.apexAccent)
                    .font(.apexLabelMedium)
                }
            }
            
            // Session summary
            Text("Skied \(session.totalRuns) runs at \(session.resort?.name ?? "Unknown Resort")")
                .font(.apexBodyMedium)
                .foregroundColor(.apexTextSecondary)
            
            // Stats
            HStack(spacing: 20) {
                ActivityStatPill(
                    icon: "mountain.2.fill",
                    value: "\(session.totalRuns)",
                    label: "runs"
                )
                
                ActivityStatPill(
                    icon: "arrow.up",
                    value: formatVertical(session.totalVertical),
                    label: "vertical"
                )
                
                ActivityStatPill(
                    icon: "speedometer",
                    value: "\(Int(session.maxSpeed))",
                    label: "km/h max"
                )
                
                Spacer()
            }
            
            // Action buttons
            HStack(spacing: 16) {
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Image(systemName: "heart")
                            .font(.caption)
                        Text("Like")
                            .font(.apexLabelSmall)
                    }
                    .foregroundColor(.apexTextSecondary)
                }
                
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Image(systemName: "message")
                            .font(.caption)
                        Text("Comment")
                            .font(.apexLabelSmall)
                    }
                    .foregroundColor(.apexTextSecondary)
                }
                
                if !isCurrentUser {
                    Button(action: {}) {
                        HStack(spacing: 4) {
                            Image(systemName: "trophy")
                                .font(.caption)
                            Text("Challenge")
                                .font(.apexLabelSmall)
                        }
                        .foregroundColor(.apexAccent)
                    }
                }
                
                Spacer()
            }
        }
        .padding(16)
        .background(Color.apexSurface)
        .cornerRadius(12)
    }
    
    private func formatTimeAgo(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    private func formatVertical(_ meters: Double) -> String {
        let feet = meters * 3.28084
        if feet >= 1000 {
            return String(format: "%.1fk", feet / 1000)
        } else {
            return String(format: "%.0f", feet)
        }
    }
}

// MARK: - Activity Stat Pill

struct ActivityStatPill: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.apexAccent)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.apexLabelMedium)
                    .fontWeight(.semibold)
                    .foregroundColor(.apexTextPrimary)
                
                Text(label)
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextTertiary)
            }
        }
    }
}

// MARK: - Community Highlight Card

struct CommunityHighlightCard: View {
    let title: String
    let subtitle: String
    let value: String
    let username: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "crown.fill")
                    .font(.caption)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.apexLabelMedium)
                    .fontWeight(.medium)
                    .foregroundColor(.apexTextPrimary)
                
                Spacer()
            }
            
            Text(value)
                .font(.apexTitleLarge)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(subtitle)
                .font(.apexLabelSmall)
                .foregroundColor(.apexTextSecondary)
            
            Text(username)
                .font(.apexLabelSmall)
                .foregroundColor(.apexTextTertiary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.apexSurface)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Friend Request Card

struct FriendRequestCard: View {
    let request: FriendRequest
    
    var body: some View {
        HStack {
            Image(systemName: request.avatar)
                .font(.title2)
                .foregroundColor(.apexAccent)
                .frame(width: 40, height: 40)
                .background(Color.apexSurface)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(request.username)
                    .font(.apexTitleSmall)
                    .foregroundColor(.apexTextPrimary)
                
                Text("\(request.mutualFriends) mutual friends")
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextSecondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button("Accept") {
                    // Accept friend request
                }
                .buttonStyle(PrimaryButtonStyle(size: .small))
                
                Button("Decline") {
                    // Decline friend request
                }
                .buttonStyle(SecondaryButtonStyle(size: .small))
            }
        }
        .padding(12)
        .background(Color.apexSurface)
        .cornerRadius(12)
    }
}

// MARK: - Friend Card

struct FriendCard: View {
    let friend: Friend
    
    var body: some View {
        HStack {
            ZStack(alignment: .bottomTrailing) {
                Image(systemName: friend.avatar)
                    .font(.title2)
                    .foregroundColor(.apexAccent)
                    .frame(width: 40, height: 40)
                    .background(Color.apexSurface)
                    .clipShape(Circle())
                
                if friend.isOnline {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(Color.apexBackground, lineWidth: 2)
                        )
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(friend.username)
                    .font(.apexTitleSmall)
                    .foregroundColor(.apexTextPrimary)
                
                if let lastSession = friend.lastSession {
                    Text("Last session \(formatTimeAgo(lastSession))")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextSecondary)
                } else {
                    Text("No recent activity")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
            }
            
            Spacer()
            
            Button("Message") {
                // Open message
            }
            .buttonStyle(SecondaryButtonStyle(size: .small))
        }
        .padding(12)
        .background(Color.apexSurface)
        .cornerRadius(12)
    }
    
    private func formatTimeAgo(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Challenge Card

struct ChallengeCard: View {
    let challenge: Challenge
    let isActive: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text(challenge.title)
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Spacer()
                
                if isActive {
                    Text("ACTIVE")
                        .font(.apexLabelSmall)
                        .fontWeight(.bold)
                        .foregroundColor(.apexSuccess)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.apexSuccess.opacity(0.1))
                        .cornerRadius(6)
                }
            }
            
            Text(challenge.description)
                .font(.apexBodyMedium)
                .foregroundColor(.apexTextSecondary)
            
            // Progress (if active)
            if isActive {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Progress")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextSecondary)
                        
                        Spacer()
                        
                        Text("\(Int(challenge.progress * 100))%")
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexAccent)
                    }
                    
                    ProgressView(value: challenge.progress)
                        .tint(.apexAccent)
                }
            }
            
            // Footer
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Target: \(challenge.target)")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextSecondary)
                    
                    Text("\(challenge.participants) participants")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextTertiary)
                }
                
                Spacer()
                
                if !isActive {
                    Button("Join") {
                        // Join challenge
                    }
                    .buttonStyle(PrimaryButtonStyle(size: .small))
                }
            }
        }
        .padding(16)
        .background(Color.apexSurface)
        .cornerRadius(12)
    }
}

// MARK: - Leaderboard Preview Card

struct LeaderboardPreviewCard: View {
    let title: String
    let yourRank: Int
    let totalParticipants: Int
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.apexTitleSmall)
                .foregroundColor(.apexTextPrimary)
            
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your Rank")
                        .font(.apexLabelSmall)
                        .foregroundColor(.apexTextSecondary)
                    
                    Text("#\(yourRank)")
                        .font(.apexDisplaySmall)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                }
                
                Spacer()
                
                Text("of \(totalParticipants)")
                    .font(.apexLabelMedium)
                    .foregroundColor(.apexTextTertiary)
            }
        }
        .padding(16)
        .background(Color.apexSurface)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Share Session View

struct ShareSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Share Your Session")
                    .font(.apexHeadlineMedium)
                    .foregroundColor(.apexTextPrimary)
                
                if let recentSession = dataManager.sessions.first {
                    ShareableSessionCard(session: recentSession)
                }
                
                VStack(spacing: 16) {
                    Button("Share to Instagram Stories") {
                        // Share to Instagram
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    
                    Button("Share to Snapchat") {
                        // Share to Snapchat
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    
                    Button("Save Image") {
                        // Save to photos
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                
                Spacer()
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Shareable Session Card

struct ShareableSessionCard: View {
    let session: SkiSession
    
    var body: some View {
        VStack(spacing: 16) {
            // Apex branding
            HStack {
                Text("APEX")
                    .font(.apexBrandTitle)
                    .foregroundColor(.apexAccent)
                
                Spacer()
                
                Text(session.date, style: .date)
                    .font(.apexLabelMedium)
                    .foregroundColor(.apexTextSecondary)
            }
            
            // Main stats
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(session.totalRuns)")
                        .font(.apexHeroStat)
                        .foregroundColor(.apexAccent)
                    
                    Text("RUNS")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
                
                VStack(spacing: 4) {
                    Text(formatVertical(session.totalVertical))
                        .font(.apexHeroStat)
                        .foregroundColor(.trailGreen)
                    
                    Text("VERTICAL")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
                
                VStack(spacing: 4) {
                    Text("\(Int(session.maxSpeed))")
                        .font(.apexHeroStat)
                        .foregroundColor(.speedFast)
                    
                    Text("KM/H MAX")
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
            }
            
            // Resort
            if let resort = session.resort {
                HStack {
                    Image(systemName: "mountain.2.fill")
                        .foregroundColor(.apexAccent)
                    
                    Text(resort.name)
                        .font(.apexTitleMedium)
                        .foregroundColor(.apexTextPrimary)
                    
                    Spacer()
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.apexGradient)
        )
        .foregroundColor(.white)
    }
    
    private func formatVertical(_ meters: Double) -> String {
        let feet = meters * 3.28084
        if feet >= 1000 {
            return String(format: "%.1fk", feet / 1000)
        } else {
            return String(format: "%.0f", feet)
        }
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.apexTextTertiary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextSecondary)
                
                Text(subtitle)
                    .font(.apexBodyMedium)
                    .foregroundColor(.apexTextTertiary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
    }
}
