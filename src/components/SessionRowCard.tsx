import React from 'react';
import {
  View,
  Text,
  StyleSheet,
  TouchableOpacity,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';

// Context
import { SkiSession } from '../context/TrackingContext';

// Constants
import { Colors } from '../constants/Colors';
import { Typography } from '../constants/Typography';

interface SessionRowCardProps {
  session: SkiSession;
  onPress?: () => void;
}

export function SessionRowCard({ session, onPress }: SessionRowCardProps) {
  const formatDuration = (duration: number): string => {
    const hours = Math.floor(duration / 3600);
    const minutes = Math.floor((duration % 3600) / 60);

    if (hours > 0) {
      return `${hours}h ${minutes}m`;
    } else {
      return `${minutes}m`;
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

  const getDuration = (): number => {
    const endTime = session.endTime || new Date();
    return (endTime.getTime() - session.startTime.getTime()) / 1000;
  };

  return (
    <TouchableOpacity
      style={styles.container}
      onPress={onPress}
      activeOpacity={0.7}
    >
      {/* Date indicator */}
      <View style={styles.dateContainer}>
        <Text style={styles.dayText}>
          {session.date.getDate()}
        </Text>
        <Text style={styles.monthText}>
          {session.date.toLocaleDateString('en-US', { month: 'short' })}
        </Text>
      </View>

      {/* Session info */}
      <View style={styles.sessionInfo}>
        <Text style={styles.resortName} numberOfLines={1}>
          {session.resort?.name || 'Unknown Resort'}
        </Text>
        <View style={styles.sessionDetails}>
          <Text style={styles.detailText}>
            {session.runs.length} runs
          </Text>
          <Text style={styles.separator}>•</Text>
          <Text style={styles.detailText}>
            {formatDuration(getDuration())}
          </Text>
        </View>
      </View>

      {/* Key stats */}
      <View style={styles.statsContainer}>
        <View style={styles.statItem}>
          <Text style={styles.statValue}>
            {formatVertical(session.totalVertical)}
          </Text>
          <Text style={styles.statLabel}>vertical</Text>
        </View>
        <View style={styles.statItem}>
          <Text style={styles.statValueOrange}>
            {Math.round(session.maxSpeed)}
          </Text>
          <Text style={styles.statLabel}>km/h</Text>
        </View>
      </View>

      {/* Chevron */}
      <Ionicons
        name="chevron-forward"
        size={16}
        color={Colors.iceSilver}
      />
    </TouchableOpacity>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: Colors.charcoalGray,
    borderRadius: 20,
    padding: 20,
    marginBottom: 12,
    shadowColor: Colors.midnightNavy,
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.06,
    shadowRadius: 8,
    elevation: 2,
    gap: 16,
  },
  dateContainer: {
    alignItems: 'center',
    width: 44,
  },
  dayText: {
    ...Typography.titleLarge,
    fontWeight: 'bold',
    color: Colors.glacierBlue,
  },
  monthText: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
  sessionInfo: {
    flex: 1,
    gap: 6,
  },
  resortName: {
    ...Typography.titleMedium,
    color: Colors.snowWhite,
  },
  sessionDetails: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  detailText: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  separator: {
    color: Colors.iceSilver,
  },
  statsContainer: {
    flexDirection: 'row',
    gap: 16,
  },
  statItem: {
    alignItems: 'flex-end',
  },
  statValue: {
    ...Typography.titleSmall,
    fontWeight: '600',
    color: Colors.alpineTeal,
  },
  statValueOrange: {
    ...Typography.titleSmall,
    fontWeight: '600',
    color: Colors.sunsetOrange,
  },
  statLabel: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
});
