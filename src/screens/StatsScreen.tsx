import React, { useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  StyleSheet,
  TouchableOpacity,
  Dimensions,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';

// Context
import { useData } from '../context/DataContext';

// Components
import { HeroStatCard } from '../components/HeroStatCard';
import { StatCard } from '../components/StatCard';
import { SessionRowCard } from '../components/SessionRowCard';

// Constants
import { Colors, Gradients } from '../constants/Colors';
import { Typography, TextStyles } from '../constants/Typography';

const { width } = Dimensions.get('window');

type Timeframe = 'season' | 'year' | 'allTime';

export default function StatsScreen() {
  const { state: dataState, getTotalStats } = useData();
  const [selectedTimeframe, setSelectedTimeframe] = useState<Timeframe>('season');

  const totalStats = getTotalStats();

  const formatVertical = (meters: number): string => {
    const feet = meters * 3.28084;
    if (feet >= 1000) {
      return `${(feet / 1000).toFixed(1)}k`;
    } else {
      return `${Math.round(feet)}`;
    }
  };

  const formatDistance = (meters: number): string => {
    const km = meters / 1000;
    return `${km.toFixed(1)} km`;
  };

  const formatTotalTime = (seconds: number): string => {
    const hours = Math.floor(seconds / 3600);
    if (hours >= 24) {
      const days = Math.floor(hours / 24);
      return `${days}d ${hours % 24}h`;
    } else {
      return `${hours}h`;
    }
  };

  const getTimeframeDisplayName = (timeframe: Timeframe): string => {
    switch (timeframe) {
      case 'season': return 'Season';
      case 'year': return 'Year';
      case 'allTime': return 'All Time';
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView
        style={styles.scrollView}
        contentContainerStyle={styles.scrollContent}
        showsVerticalScrollIndicator={false}
      >
        {/* Header */}
        <View style={styles.header}>
          <Text style={[TextStyles.sectionHeader, { color: Colors.snowWhite }]}>
            Statistics
          </Text>
        </View>

        {/* Timeframe Selector */}
        <View style={styles.timeframeSelector}>
          {(['season', 'year', 'allTime'] as Timeframe[]).map((timeframe) => (
            <TouchableOpacity
              key={timeframe}
              style={[
                styles.timeframeButton,
                selectedTimeframe === timeframe && styles.timeframeButtonActive,
              ]}
              onPress={() => setSelectedTimeframe(timeframe)}
            >
              <Text
                style={[
                  styles.timeframeButtonText,
                  selectedTimeframe === timeframe && styles.timeframeButtonTextActive,
                ]}
              >
                {getTimeframeDisplayName(timeframe)}
              </Text>
            </TouchableOpacity>
          ))}
        </View>

        {/* Hero Stats */}
        <View style={styles.section}>
          <HeroStatCard
            title="Total Vertical"
            value={formatVertical(totalStats.totalVertical)}
            subtitle={getTimeframeDisplayName(selectedTimeframe)}
            icon="mountain"
            gradient={Gradients.mountainSunrise}
            isAnimated={true}
          />

          <View style={styles.statsGrid}>
            <StatCard
              title="Runs"
              value={totalStats.totalRuns.toString()}
              subtitle={getTimeframeDisplayName(selectedTimeframe)}
              icon="trending-up"
              color={Colors.glacierBlue}
              size="large"
            />
            <StatCard
              title="Max Speed"
              value={Math.round(totalStats.maxSpeed).toString()}
              subtitle="km/h"
              icon="speedometer"
              color={Colors.sunsetOrange}
              size="large"
            />
          </View>
        </View>

        {/* Performance Charts Placeholder */}
        <View style={styles.section}>
          <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
            Performance
          </Text>

          <View style={styles.chartPlaceholder}>
            <Ionicons name="bar-chart" size={32} color={Colors.iceSilver} />
            <Text style={styles.chartPlaceholderText}>
              Runs per Session Chart
            </Text>
            <Text style={styles.chartPlaceholderSubtext}>
              Visual analytics coming soon
            </Text>
          </View>

          <View style={styles.chartPlaceholder}>
            <Ionicons name="analytics" size={32} color={Colors.iceSilver} />
            <Text style={styles.chartPlaceholderText}>
              Speed Distribution
            </Text>
            <Text style={styles.chartPlaceholderSubtext}>
              Heatmap visualization coming soon
            </Text>
          </View>
        </View>

        {/* Detailed Statistics */}
        <View style={styles.section}>
          <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
            Detailed Statistics
          </Text>

          <View style={styles.detailedStatsGrid}>
            <StatCard
              title="Sessions"
              value={totalStats.totalSessions.toString()}
              subtitle="All Time"
              icon="calendar"
              color={Colors.glacierBlue}
              size="medium"
            />
            <StatCard
              title="Total Time"
              value={formatTotalTime(totalStats.totalTime)}
              subtitle="On Snow"
              icon="time"
              color={Colors.alpineTeal}
              size="medium"
            />
            <StatCard
              title="Distance"
              value={formatDistance(totalStats.totalDistance)}
              subtitle="All Time"
              icon="map"
              color={Colors.alpineTeal}
              size="medium"
            />
            <StatCard
              title="Calories"
              value={Math.round(totalStats.totalCalories).toString()}
              subtitle="Burned"
              icon="flame"
              color={Colors.sunsetOrange}
              size="medium"
            />
            <StatCard
              title="Avg Runs/Day"
              value={totalStats.averageRunsPerSession.toFixed(1)}
              subtitle="Per Session"
              icon="trending-up"
              color={Colors.glacierBlue}
              size="medium"
            />
            <StatCard
              title="Avg Vertical/Day"
              value={formatVertical(totalStats.averageVerticalPerSession)}
              subtitle="Per Session"
              icon="arrow-up-circle"
              color={Colors.alpineTeal}
              size="medium"
            />
          </View>
        </View>

        {/* Session History */}
        <View style={styles.section}>
          <View style={styles.sectionHeader}>
            <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
              Recent Sessions
            </Text>
            <TouchableOpacity>
              <Text style={[TextStyles.caption, { color: Colors.glacierBlue }]}>
                View All
              </Text>
            </TouchableOpacity>
          </View>

          {dataState.sessions.slice(0, 5).map((session) => (
            <SessionRowCard key={session.id} session={session} />
          ))}
        </View>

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
  scrollView: {
    flex: 1,
  },
  scrollContent: {
    paddingHorizontal: 20,
    paddingTop: 8,
  },
  header: {
    marginBottom: 24,
  },
  timeframeSelector: {
    flexDirection: 'row',
    backgroundColor: Colors.charcoalGray,
    borderRadius: 12,
    padding: 4,
    marginBottom: 32,
  },
  timeframeButton: {
    flex: 1,
    paddingVertical: 12,
    alignItems: 'center',
    borderRadius: 8,
  },
  timeframeButtonActive: {
    backgroundColor: Colors.glacierBlue,
  },
  timeframeButtonText: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
    fontWeight: '500',
  },
  timeframeButtonTextActive: {
    color: Colors.snowWhite,
    fontWeight: '600',
  },
  section: {
    marginBottom: 32,
  },
  sectionHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 16,
  },
  sectionTitle: {
    color: Colors.snowWhite,
  },
  statsGrid: {
    flexDirection: 'row',
    gap: 16,
    marginTop: 16,
  },
  detailedStatsGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 16,
  },
  chartPlaceholder: {
    backgroundColor: Colors.charcoalGray,
    borderRadius: 12,
    height: 200,
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 16,
    gap: 8,
  },
  chartPlaceholderText: {
    ...Typography.titleMedium,
    color: Colors.frostGray,
  },
  chartPlaceholderSubtext: {
    ...Typography.labelMedium,
    color: Colors.iceSilver,
  },
});
