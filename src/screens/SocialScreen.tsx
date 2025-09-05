import React, { useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  StyleSheet,
  TouchableOpacity,
  Image,
  Dimensions,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradientWrapperWrapper } from '../components/LinearGradientWrapperWrapper';

// Context
import { useData } from '../context/DataContext';

// Constants
import { Colors, Gradients } from '../constants/Colors';
import { Typography, TextStyles } from '../constants/Typography';

const { width } = Dimensions.get('window');

interface LeaderboardEntry {
  id: string;
  name: string;
  avatar?: string;
  rank: number;
  totalVertical: number;
  totalRuns: number;
  badge?: 'gold' | 'silver' | 'bronze';
}

interface Challenge {
  id: string;
  title: string;
  description: string;
  target: number;
  progress: number;
  unit: string;
  icon: keyof typeof Ionicons.glyphMap;
  color: string;
  endDate: Date;
}

export default function SocialScreen() {
  const { getTotalStats } = useData();
  const [selectedTab, setSelectedTab] = useState<'leaderboard' | 'challenges'>('leaderboard');
  
  const totalStats = getTotalStats();

  // Mock leaderboard data
  const leaderboard: LeaderboardEntry[] = [
    { id: '1', name: 'Alex Chen', rank: 1, totalVertical: 45000, totalRuns: 120, badge: 'gold' },
    { id: '2', name: 'Sarah Kim', rank: 2, totalVertical: 42000, totalRuns: 115, badge: 'silver' },
    { id: '3', name: 'Mike Johnson', rank: 3, totalVertical: 38000, totalRuns: 98, badge: 'bronze' },
    { id: '4', name: 'You', rank: 4, totalVertical: totalStats.totalVertical, totalRuns: totalStats.totalRuns },
    { id: '5', name: 'Emma Wilson', rank: 5, totalVertical: 32000, totalRuns: 85 },
    { id: '6', name: 'David Lee', rank: 6, totalVertical: 28000, totalRuns: 75 },
  ];

  // Mock challenges data
  const challenges: Challenge[] = [
    {
      id: '1',
      title: 'Vertical Challenger',
      description: 'Reach 50,000 ft of vertical this season',
      target: 50000,
      progress: totalStats.totalVertical * 3.28084, // Convert to feet
      unit: 'ft',
      icon: 'mountain',
      color: Colors.glacierBlue,
      endDate: new Date('2024-04-30'),
    },
    {
      id: '2',
      title: 'Century Club',
      description: 'Complete 100 runs this season',
      target: 100,
      progress: totalStats.totalRuns,
      unit: 'runs',
      icon: 'trophy',
      color: Colors.sunsetOrange,
      endDate: new Date('2024-04-30'),
    },
    {
      id: '3',
      title: 'Speed Demon',
      description: 'Hit 80+ km/h in a single run',
      target: 80,
      progress: totalStats.maxSpeed,
      unit: 'km/h',
      icon: 'flash',
      color: Colors.alpineTeal,
      endDate: new Date('2024-04-30'),
    },
  ];

  const formatVertical = (meters: number): string => {
    const feet = meters * 3.28084;
    if (feet >= 1000) {
      return `${(feet / 1000).toFixed(1)}k`;
    } else {
      return `${Math.round(feet)}`;
    }
  };

  const getRankIcon = (rank: number): keyof typeof Ionicons.glyphMap => {
    switch (rank) {
      case 1: return 'trophy';
      case 2: return 'medal';
      case 3: return 'ribbon';
      default: return 'person-circle';
    }
  };

  const getRankColor = (badge?: 'gold' | 'silver' | 'bronze'): string => {
    switch (badge) {
      case 'gold': return '#FFD700';
      case 'silver': return '#C0C0C0';
      case 'bronze': return '#CD7F32';
      default: return Colors.iceSilver;
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      {/* Header */}
      <View style={styles.header}>
        <Text style={[TextStyles.sectionHeader, { color: Colors.snowWhite }]}>
          Social
        </Text>
        <TouchableOpacity style={styles.shareButton}>
          <Ionicons name="share-outline" size={24} color={Colors.glacierBlue} />
        </TouchableOpacity>
      </View>

      {/* Tab Selector */}
      <View style={styles.tabSelector}>
        <TouchableOpacity
          style={[
            styles.tabButton,
            selectedTab === 'leaderboard' && styles.tabButtonActive,
          ]}
          onPress={() => setSelectedTab('leaderboard')}
        >
          <Text
            style={[
              styles.tabButtonText,
              selectedTab === 'leaderboard' && styles.tabButtonTextActive,
            ]}
          >
            Leaderboard
          </Text>
        </TouchableOpacity>
        <TouchableOpacity
          style={[
            styles.tabButton,
            selectedTab === 'challenges' && styles.tabButtonActive,
          ]}
          onPress={() => setSelectedTab('challenges')}
        >
          <Text
            style={[
              styles.tabButtonText,
              selectedTab === 'challenges' && styles.tabButtonTextActive,
            ]}
          >
            Challenges
          </Text>
        </TouchableOpacity>
      </View>

      <ScrollView
        style={styles.scrollView}
        contentContainerStyle={styles.scrollContent}
        showsVerticalScrollIndicator={false}
      >
        {selectedTab === 'leaderboard' ? (
          <View style={styles.leaderboardContent}>
            {/* Your Rank Card */}
            <View style={styles.yourRankCard}>
              <LinearGradientWrapper
                colors={Gradients.primary}
                start={{ x: 0, y: 0 }}
                end={{ x: 1, y: 1 }}
                style={styles.yourRankGradient}
              >
                <View style={styles.yourRankInfo}>
                  <Text style={styles.yourRankTitle}>Your Rank</Text>
                  <Text style={styles.yourRankNumber}>#4</Text>
                </View>
                <View style={styles.yourRankStats}>
                  <Text style={styles.yourRankStat}>
                    {formatVertical(totalStats.totalVertical)} ft
                  </Text>
                  <Text style={styles.yourRankStatLabel}>vertical</Text>
                </View>
              </LinearGradientWrapper>
            </View>

            {/* Leaderboard List */}
            <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
              Season Leaderboard
            </Text>

            {leaderboard.map((entry, index) => (
              <View
                key={entry.id}
                style={[
                  styles.leaderboardItem,
                  entry.name === 'You' && styles.leaderboardItemHighlighted,
                ]}
              >
                {/* Rank */}
                <View style={styles.rankContainer}>
                  <Ionicons
                    name={getRankIcon(entry.rank)}
                    size={24}
                    color={getRankColor(entry.badge)}
                  />
                  <Text style={styles.rankNumber}>{entry.rank}</Text>
                </View>

                {/* Profile */}
                <View style={styles.profileContainer}>
                  <View style={styles.avatar}>
                    <Ionicons name="person" size={20} color={Colors.glacierBlue} />
                  </View>
                  <View style={styles.profileInfo}>
                    <Text style={[
                      styles.profileName,
                      entry.name === 'You' && styles.profileNameHighlighted,
                    ]}>
                      {entry.name}
                    </Text>
                    <Text style={styles.profileStats}>
                      {entry.totalRuns} runs
                    </Text>
                  </View>
                </View>

                {/* Stats */}
                <View style={styles.entryStats}>
                  <Text style={styles.entryStatValue}>
                    {formatVertical(entry.totalVertical)}
                  </Text>
                  <Text style={styles.entryStatLabel}>ft</Text>
                </View>
              </View>
            ))}
          </View>
        ) : (
          <View style={styles.challengesContent}>
            <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
              Active Challenges
            </Text>

            {challenges.map((challenge) => (
              <View key={challenge.id} style={styles.challengeCard}>
                <View style={styles.challengeHeader}>
                  <Ionicons name={challenge.icon} size={24} color={challenge.color} />
                  <View style={styles.challengeInfo}>
                    <Text style={styles.challengeTitle}>{challenge.title}</Text>
                    <Text style={styles.challengeDescription}>{challenge.description}</Text>
                  </View>
                </View>

                <View style={styles.challengeProgress}>
                  <View style={styles.progressStats}>
                    <Text style={styles.progressCurrent}>
                      {Math.round(challenge.progress).toLocaleString()}
                    </Text>
                    <Text style={styles.progressTarget}>
                      / {challenge.target.toLocaleString()} {challenge.unit}
                    </Text>
                  </View>

                  <View style={styles.progressBarContainer}>
                    <View style={styles.progressBarBackground}>
                      <View
                        style={[
                          styles.progressBarFill,
                          {
                            width: `${Math.min((challenge.progress / challenge.target) * 100, 100)}%`,
                            backgroundColor: challenge.color,
                          },
                        ]}
                      />
                    </View>
                    <Text style={styles.progressPercentage}>
                      {Math.round((challenge.progress / challenge.target) * 100)}%
                    </Text>
                  </View>
                </View>
              </View>
            ))}
          </View>
        )}

        <View style={{ height: 100 }} />
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: Colors.midnightNavy,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingTop: 8,
    paddingBottom: 16,
  },
  shareButton: {
    padding: 4,
  },
  tabSelector: {
    flexDirection: 'row',
    backgroundColor: Colors.charcoalGray,
    borderRadius: 12,
    margin: 20,
    padding: 4,
  },
  tabButton: {
    flex: 1,
    paddingVertical: 12,
    alignItems: 'center',
    borderRadius: 8,
  },
  tabButtonActive: {
    backgroundColor: Colors.glacierBlue,
  },
  tabButtonText: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
    fontWeight: '500',
  },
  tabButtonTextActive: {
    color: Colors.snowWhite,
    fontWeight: '600',
  },
  scrollView: {
    flex: 1,
  },
  scrollContent: {
    paddingHorizontal: 20,
  },
  sectionTitle: {
    color: Colors.snowWhite,
    marginBottom: 16,
  },

  // Leaderboard Styles
  leaderboardContent: {
    gap: 16,
  },
  yourRankCard: {
    borderRadius: 20,
    overflow: 'hidden',
    marginBottom: 16,
  },
  yourRankGradient: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    padding: 24,
  },
  yourRankInfo: {
    alignItems: 'flex-start',
  },
  yourRankTitle: {
    ...Typography.labelMedium,
    color: Colors.snowWhite + 'CC',
    marginBottom: 4,
  },
  yourRankNumber: {
    ...Typography.displayMedium,
    color: Colors.snowWhite,
    fontWeight: 'bold',
  },
  yourRankStats: {
    alignItems: 'flex-end',
  },
  yourRankStat: {
    ...Typography.titleLarge,
    color: Colors.snowWhite,
    fontWeight: '600',
  },
  yourRankStatLabel: {
    ...Typography.labelSmall,
    color: Colors.snowWhite + 'CC',
  },
  leaderboardItem: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: Colors.charcoalGray,
    borderRadius: 16,
    padding: 16,
    gap: 16,
  },
  leaderboardItemHighlighted: {
    borderWidth: 1,
    borderColor: Colors.glacierBlue + '4D',
  },
  rankContainer: {
    alignItems: 'center',
    width: 40,
  },
  rankNumber: {
    ...Typography.labelSmall,
    color: Colors.frostGray,
    marginTop: 2,
  },
  profileContainer: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  avatar: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: Colors.midnightNavy,
    justifyContent: 'center',
    alignItems: 'center',
  },
  profileInfo: {
    flex: 1,
  },
  profileName: {
    ...Typography.titleMedium,
    color: Colors.snowWhite,
    marginBottom: 2,
  },
  profileNameHighlighted: {
    color: Colors.glacierBlue,
  },
  profileStats: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  entryStats: {
    alignItems: 'flex-end',
  },
  entryStatValue: {
    ...Typography.titleMedium,
    color: Colors.alpineTeal,
    fontWeight: '600',
  },
  entryStatLabel: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },

  // Challenges Styles
  challengesContent: {
    gap: 16,
  },
  challengeCard: {
    backgroundColor: Colors.charcoalGray,
    borderRadius: 20,
    padding: 20,
    gap: 16,
  },
  challengeHeader: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 16,
  },
  challengeInfo: {
    flex: 1,
  },
  challengeTitle: {
    ...Typography.titleMedium,
    color: Colors.snowWhite,
    marginBottom: 4,
  },
  challengeDescription: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  challengeProgress: {
    gap: 12,
  },
  progressStats: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 4,
  },
  progressCurrent: {
    ...Typography.titleLarge,
    color: Colors.glacierBlue,
    fontWeight: '600',
  },
  progressTarget: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  progressBarContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  progressBarBackground: {
    flex: 1,
    height: 8,
    backgroundColor: Colors.midnightNavy,
    borderRadius: 4,
    overflow: 'hidden',
  },
  progressBarFill: {
    height: '100%',
    borderRadius: 4,
  },
  progressPercentage: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
    width: 35,
    textAlign: 'right',
  },
});
