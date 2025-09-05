import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  ScrollView,
  TouchableOpacity,
  StyleSheet,
  Dimensions,
  Alert,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradientWrapper } from '../components/LinearGradientWrapper';

// Context
import { useTracking } from '../context/TrackingContext';
import { useData } from '../context/DataContext';
import { useLocation } from '../context/LocationContext';

// Components
import { HeroStatCard } from '../components/HeroStatCard';
import { StatCard } from '../components/StatCard';
import { LiveSessionCard } from '../components/LiveSessionCard';
import { SessionRowCard } from '../components/SessionRowCard';
import { WeatherCard } from '../components/WeatherCard';

// Constants
import { Colors, Gradients } from '../constants/Colors';
import { Typography, TextStyles } from '../constants/Typography';

const { width } = Dimensions.get('window');

export default function DashboardScreen() {
  const { state: trackingState, startTracking, stopTracking } = useTracking();
  const { state: dataState, getTotalStats, getTodayStats } = useData();
  const { state: locationState } = useLocation();
  
  const [currentTime, setCurrentTime] = useState(new Date());
  
  // Update time every second
  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentTime(new Date());
    }, 1000);
    
    return () => clearInterval(timer);
  }, []);

  const totalStats = getTotalStats();
  const todayStats = getTodayStats();

  const handleMainAction = () => {
    if (trackingState.isTracking) {
      Alert.alert(
        'End Session',
        'Are you sure you want to end your current session?',
        [
          { text: 'Cancel', style: 'cancel' },
          { text: 'End Session', style: 'destructive', onPress: stopTracking },
        ]
      );
    } else {
      startTracking();
    }
  };

  const formatDuration = (duration: number): string => {
    const hours = Math.floor(duration / 3600);
    const minutes = Math.floor((duration % 3600) / 60);
    const seconds = Math.floor(duration % 60);

    if (hours > 0) {
      return `${hours}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
    } else {
      return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
    }
  };

  const formatVertical = (meters: number): string => {
    const feet = meters * 3.28084;
    if (feet >= 1000) {
      return `${(feet / 1000).toFixed(1)}k`;
    } else {
      return `${Math.round(feet)}`;
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView
        style={styles.scrollView}
        contentContainerStyle={styles.scrollContent}
        showsVerticalScrollIndicator={false}
      >
        {/* Header Section */}
        <View style={styles.header}>
          <View style={styles.headerTop}>
            <View style={styles.headerLeft}>
              <Text style={[TextStyles.brandTitle, { color: Colors.glacierBlue }]}>
                APEX
              </Text>
              <Text style={[TextStyles.caption, { color: Colors.frostGray }]}>
                {currentTime.toLocaleDateString()}
              </Text>
            </View>

            <View style={styles.headerRight}>
              {locationState.currentResort && (
                <View style={styles.locationIndicator}>
                  <Ionicons name="mountain" size={12} color={Colors.glacierBlue} />
                  <Text style={[TextStyles.caption, { color: Colors.snowWhite, marginLeft: 4 }]}>
                    {locationState.currentResort.name}
                  </Text>
                </View>
              )}
              
              <TouchableOpacity style={styles.profileButton}>
                <Ionicons name="person-circle" size={24} color={Colors.alpineTeal} />
              </TouchableOpacity>
            </View>
          </View>

          {/* Main Action Button */}
          <TouchableOpacity style={styles.mainActionButton} onPress={handleMainAction}>
            <LinearGradientWrapper
              colors={trackingState.isTracking ? ['#FF4757', '#FF3742'] : Gradients.primary}
              start={{ x: 0, y: 0 }}
              end={{ x: 1, y: 1 }}
              style={styles.mainActionGradient}
            >
              <Ionicons
                name={trackingState.isTracking ? 'stop' : 'play'}
                size={24}
                color={Colors.snowWhite}
              />
              <View style={styles.mainActionText}>
                <Text style={[TextStyles.sectionHeader, { color: Colors.snowWhite }]}>
                  {trackingState.isTracking ? 'End Session' : 'Start Tracking'}
                </Text>
                <Text style={[TextStyles.caption, { color: Colors.snowWhite + 'CC' }]}>
                  {trackingState.isTracking ? 'Tap to finish' : 'Hit the slopes!'}
                </Text>
              </View>
              
              {trackingState.isTracking && (
                <View style={styles.liveIndicator}>
                  <View style={styles.liveDot} />
                  <Text style={[TextStyles.caption, { color: '#FF4757', fontWeight: 'bold' }]}>
                    LIVE
                  </Text>
                </View>
              )}
            </LinearGradientWrapper>
          </TouchableOpacity>
        </View>

        {/* Hero Performance Section */}
        <View style={styles.section}>
          <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
            Today's Performance
          </Text>

          <HeroStatCard
            title="Vertical Drop"
            value={formatVertical(todayStats.totalVertical)}
            subtitle="Today"
            icon="mountain"
            gradient={Gradients.mountainSunrise}
          />

          <View style={styles.statsGrid}>
            <StatCard
              title="Runs"
              value={todayStats.totalRuns.toString()}
              subtitle="Today"
              icon="trending-up"
              color={Colors.glacierBlue}
              size="large"
            />
            <StatCard
              title="Top Speed"
              value={Math.round(todayStats.maxSpeed).toString()}
              subtitle="km/h"
              icon="speedometer"
              color={Colors.sunsetOrange}
              size="large"
            />
          </View>
        </View>

        {/* Live Session Section */}
        {trackingState.isTracking && trackingState.currentSession && (
          <View style={styles.section}>
            <View style={styles.sectionHeader}>
              <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
                Live Session
              </Text>
              <Text style={[TextStyles.monoStat, { color: Colors.glacierBlue }]}>
                {formatDuration(
                  (currentTime.getTime() - trackingState.currentSession.startTime.getTime()) / 1000
                )}
              </Text>
            </View>
            
            <LiveSessionCard session={trackingState.currentSession} />
          </View>
        )}

        {/* Performance Overview */}
        <View style={styles.section}>
          <View style={styles.sectionHeader}>
            <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
              Performance Overview
            </Text>
            <TouchableOpacity>
              <Text style={[TextStyles.caption, { color: Colors.glacierBlue }]}>
                View All
              </Text>
            </TouchableOpacity>
          </View>

          <View style={styles.performanceGrid}>
            <StatCard
              title="Total Sessions"
              value={totalStats.totalSessions.toString()}
              subtitle="All Time"
              icon="calendar"
              color={Colors.glacierBlue}
              size="medium"
            />
            <StatCard
              title="Distance"
              value={`${(totalStats.totalDistance / 1000).toFixed(1)} km`}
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
          </View>
        </View>

        {/* Recent Activity */}
        <View style={styles.section}>
          <View style={styles.sectionHeader}>
            <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
              Recent Activity
            </Text>
            <TouchableOpacity>
              <Text style={[TextStyles.caption, { color: Colors.glacierBlue }]}>
                See All
              </Text>
            </TouchableOpacity>
          </View>

          {dataState.sessions.slice(0, 3).map((session) => (
            <SessionRowCard key={session.id} session={session} />
          ))}
        </View>

        {/* Weather Section */}
        {locationState.weatherData && (
          <View style={styles.section}>
            <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
              Conditions
            </Text>
            <WeatherCard weather={locationState.weatherData} />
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
  scrollView: {
    flex: 1,
  },
  scrollContent: {
    paddingHorizontal: 20,
    paddingTop: 8,
  },
  header: {
    marginBottom: 32,
  },
  headerTop: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    marginBottom: 20,
  },
  headerLeft: {
    flex: 1,
  },
  headerRight: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  locationIndicator: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 12,
    paddingVertical: 6,
    backgroundColor: Colors.charcoalGray,
    borderRadius: 20,
    borderWidth: 1,
    borderColor: Colors.glacierBlue + '4D',
  },
  profileButton: {
    padding: 4,
  },
  mainActionButton: {
    borderRadius: 20,
    overflow: 'hidden',
    shadowColor: Colors.glacierBlue,
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.3,
    shadowRadius: 12,
    elevation: 8,
  },
  mainActionGradient: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 24,
    paddingVertical: 24,
    gap: 12,
  },
  mainActionText: {
    flex: 1,
  },
  liveIndicator: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  liveDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: '#FF4757',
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
  performanceGrid: {
    flexDirection: 'row',
    gap: 16,
    flexWrap: 'wrap',
  },
});
