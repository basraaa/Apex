import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  Animated,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradientWrapper } from './LinearGradientWrapper';

// Context
import { SkiSession } from '../context/TrackingContext';
import { useTracking } from '../context/TrackingContext';

// Constants
import { Colors, getSpeedColor } from '../constants/Colors';
import { Typography, TextStyles } from '../constants/Typography';

interface LiveSessionCardProps {
  session: SkiSession;
}

export function LiveSessionCard({ session }: LiveSessionCardProps) {
  const { state: trackingState } = useTracking();
  const [currentTime, setCurrentTime] = useState(new Date());
  const pulseAnim = new Animated.Value(1);

  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentTime(new Date());
    }, 1000);

    // Pulse animation for live indicator
    const pulseAnimation = Animated.loop(
      Animated.sequence([
        Animated.timing(pulseAnim, {
          toValue: 1.2,
          duration: 1000,
          useNativeDriver: true,
        }),
        Animated.timing(pulseAnim, {
          toValue: 1,
          duration: 1000,
          useNativeDriver: true,
        }),
      ])
    );
    pulseAnimation.start();

    return () => {
      clearInterval(timer);
      pulseAnimation.stop();
    };
  }, []);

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

  const getActivityIcon = () => {
    switch (trackingState.currentActivity) {
      case 'skiing': return 'snow';
      case 'lift': return 'arrow-up-circle';
      case 'stationary': return 'pause-circle';
      default: return 'help-circle';
    }
  };

  const getActivityColor = () => {
    switch (trackingState.currentActivity) {
      case 'skiing': return Colors.glacierBlue;
      case 'lift': return Colors.alpineTeal;
      case 'stationary': return Colors.iceSilver;
      default: return Colors.iceSilver;
    }
  };

  const getActivityTitle = () => {
    switch (trackingState.currentActivity) {
      case 'skiing': return 'Skiing';
      case 'lift': return 'On Lift';
      case 'stationary': return 'Resting';
      default: return 'Detecting...';
    }
  };

  const getActivitySubtitle = () => {
    switch (trackingState.currentActivity) {
      case 'skiing': return 'Carving turns';
      case 'lift': return 'Ascending';
      case 'stationary': return 'Taking a break';
      default: return 'Analyzing movement';
    }
  };

  const sessionDuration = (currentTime.getTime() - session.startTime.getTime()) / 1000;

  return (
    <View style={styles.container}>
      {/* Live indicator and duration */}
      <View style={styles.header}>
        <View style={styles.liveIndicator}>
          <Animated.View
            style={[
              styles.liveDot,
              { transform: [{ scale: pulseAnim }] },
            ]}
          />
          <Text style={styles.liveText}>LIVE SESSION</Text>
        </View>

        <Text style={styles.duration}>
          {formatDuration(sessionDuration)}
        </Text>
      </View>

      {/* Current activity status */}
      <View style={styles.activityContainer}>
        <Ionicons
          name={getActivityIcon()}
          size={24}
          color={getActivityColor()}
        />
        <View style={styles.activityInfo}>
          <Text style={styles.activityTitle}>
            {getActivityTitle()}
          </Text>
          <Text style={styles.activitySubtitle}>
            {getActivitySubtitle()}
          </Text>
        </View>
        <View style={styles.elevationInfo}>
          <Text style={styles.elevationValue}>
            {Math.round(trackingState.currentElevation)}m
          </Text>
          <Text style={styles.elevationLabel}>Elevation</Text>
        </View>
      </View>

      {/* Live stats grid */}
      <View style={styles.statsGrid}>
        <LiveStatItem
          title="Runs"
          value={session.runs.length.toString()}
          icon="trending-up"
          color={Colors.glacierBlue}
        />
        <LiveStatItem
          title="Vertical"
          value={formatVertical(session.totalVertical)}
          icon="arrow-up"
          color={Colors.alpineTeal}
        />
        <LiveStatItem
          title="Speed"
          value={Math.round(trackingState.currentSpeed).toString()}
          icon="speedometer"
          color={getSpeedColor(trackingState.currentSpeed)}
          subtitle="km/h"
        />
      </View>
    </View>
  );
}

interface LiveStatItemProps {
  title: string;
  value: string;
  icon: keyof typeof Ionicons.glyphMap;
  color: string;
  subtitle?: string;
}

function LiveStatItem({ title, value, icon, color, subtitle }: LiveStatItemProps) {
  return (
    <View style={styles.statItem}>
      <Ionicons name={icon} size={20} color={color} />
      <View style={styles.statContent}>
        <Text style={styles.statValue} numberOfLines={1} adjustsFontSizeToFit>
          {value}
        </Text>
        {subtitle && (
          <Text style={styles.statSubtitle}>{subtitle}</Text>
        )}
        <Text style={styles.statTitle}>{title}</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    backgroundColor: Colors.charcoalGray,
    borderRadius: 24,
    padding: 24,
    borderWidth: 1.5,
    borderColor: Colors.glacierBlue + '4D', // 30% opacity
    shadowColor: '#FF4757',
    shadowOffset: { width: 0, height: 8 },
    shadowOpacity: 0.1,
    shadowRadius: 16,
    elevation: 8,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 20,
  },
  liveIndicator: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  liveDot: {
    width: 10,
    height: 10,
    borderRadius: 5,
    backgroundColor: '#FF4757',
  },
  liveText: {
    ...Typography.labelMedium,
    fontWeight: 'bold',
    color: '#FF4757',
  },
  duration: {
    ...Typography.monoLarge,
    color: Colors.glacierBlue,
  },
  activityContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: Colors.midnightNavy + '80', // 50% opacity
    borderRadius: 16,
    padding: 16,
    marginBottom: 20,
    gap: 12,
  },
  activityInfo: {
    flex: 1,
  },
  activityTitle: {
    ...Typography.titleMedium,
    color: Colors.snowWhite,
    marginBottom: 4,
  },
  activitySubtitle: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  elevationInfo: {
    alignItems: 'flex-end',
  },
  elevationValue: {
    ...Typography.monoMedium,
    color: Colors.snowWhite,
  },
  elevationLabel: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
  statsGrid: {
    flexDirection: 'row',
    gap: 16,
  },
  statItem: {
    flex: 1,
    alignItems: 'center',
    backgroundColor: Colors.midnightNavy + '4D', // 30% opacity
    borderRadius: 16,
    paddingVertical: 16,
    gap: 10,
  },
  statContent: {
    alignItems: 'center',
    gap: 4,
  },
  statValue: {
    ...Typography.titleLarge,
    fontWeight: 'bold',
    color: Colors.snowWhite,
  },
  statSubtitle: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
  statTitle: {
    ...Typography.labelSmall,
    color: Colors.frostGray,
  },
});
