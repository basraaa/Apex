import React from 'react';
import {
  View,
  Text,
  StyleSheet,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';

// Context
import { WeatherData } from '../context/LocationContext';

// Constants
import { Colors } from '../constants/Colors';
import { Typography } from '../constants/Typography';

interface WeatherCardProps {
  weather: WeatherData;
}

export function WeatherCard({ weather }: WeatherCardProps) {
  const getWeatherIcon = (condition: string): keyof typeof Ionicons.glyphMap => {
    const lowerCondition = condition.toLowerCase();
    if (lowerCondition.includes('sun')) return 'sunny';
    if (lowerCondition.includes('cloud')) return 'cloudy';
    if (lowerCondition.includes('snow')) return 'snow';
    if (lowerCondition.includes('rain')) return 'rainy';
    if (lowerCondition.includes('wind')) return 'cloudy';
    return 'partly-sunny';
  };

  const getWeatherColor = (condition: string): string => {
    const lowerCondition = condition.toLowerCase();
    if (lowerCondition.includes('sun')) return '#FFD700';
    if (lowerCondition.includes('cloud')) return Colors.iceSilver;
    if (lowerCondition.includes('snow')) return Colors.glacierBlue;
    if (lowerCondition.includes('rain')) return Colors.glacierBlue;
    return Colors.alpineTeal;
  };

  const formatUpdateTime = (date: Date): string => {
    return date.toLocaleTimeString('en-US', {
      hour: '2-digit',
      minute: '2-digit',
      hour12: false,
    });
  };

  return (
    <View style={styles.container}>
      {/* Header */}
      <View style={styles.header}>
        <View style={styles.headerLeft}>
          <Text style={styles.title}>Current Conditions</Text>
          <Text style={styles.subtitle}>Mountain Weather</Text>
        </View>
        <View style={styles.headerRight}>
          <View style={styles.mainWeather}>
            <Ionicons
              name={getWeatherIcon(weather.condition)}
              size={32}
              color={getWeatherColor(weather.condition)}
            />
            <Text style={styles.temperature}>
              {Math.round(weather.temperature)}°C
            </Text>
          </View>
          <Text style={styles.condition}>{weather.condition}</Text>
        </View>
      </View>

      {/* Weather details grid */}
      <View style={styles.detailsGrid}>
        <WeatherDetailItem
          icon="leaf"
          title="Wind"
          value={`${Math.round(weather.windSpeed)} km/h`}
          subtitle={weather.windDirection}
        />
        <WeatherDetailItem
          icon="snow"
          title="Snow Base"
          value={`${Math.round(weather.snowBase)} cm`}
          subtitle="Base depth"
        />
        <WeatherDetailItem
          icon="cloud-snow"
          title="New Snow"
          value={`${Math.round(weather.snowfall)} cm`}
          subtitle="24 hours"
        />
      </View>

      {/* Visibility and update time */}
      <View style={styles.footer}>
        <View style={styles.visibility}>
          <Ionicons name="eye" size={12} color={Colors.iceSilver} />
          <Text style={styles.visibilityText}>
            Visibility: {Math.round(weather.visibility)} km
          </Text>
        </View>
        <Text style={styles.updateTime}>
          Updated {formatUpdateTime(weather.lastUpdated)}
        </Text>
      </View>
    </View>
  );
}

interface WeatherDetailItemProps {
  icon: keyof typeof Ionicons.glyphMap;
  title: string;
  value: string;
  subtitle: string;
}

function WeatherDetailItem({ icon, title, value, subtitle }: WeatherDetailItemProps) {
  return (
    <View style={styles.detailItem}>
      <Ionicons name={icon} size={20} color={Colors.alpineTeal} />
      <Text style={styles.detailValue} numberOfLines={1} adjustsFontSizeToFit>
        {value}
      </Text>
      <View style={styles.detailLabels}>
        <Text style={styles.detailTitle}>{title}</Text>
        <Text style={styles.detailSubtitle}>{subtitle}</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    backgroundColor: Colors.charcoalGray,
    borderRadius: 16,
    padding: 20,
    shadowColor: Colors.midnightNavy,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.08,
    shadowRadius: 12,
    elevation: 4,
    gap: 16,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
  },
  headerLeft: {
    flex: 1,
  },
  title: {
    ...Typography.titleMedium,
    color: Colors.snowWhite,
    marginBottom: 4,
  },
  subtitle: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  headerRight: {
    alignItems: 'flex-end',
  },
  mainWeather: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
    marginBottom: 4,
  },
  temperature: {
    ...Typography.displaySmall,
    fontWeight: 'bold',
    color: Colors.snowWhite,
  },
  condition: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  detailsGrid: {
    flexDirection: 'row',
    gap: 16,
  },
  detailItem: {
    flex: 1,
    alignItems: 'center',
    gap: 6,
  },
  detailValue: {
    ...Typography.titleSmall,
    fontWeight: '600',
    color: Colors.snowWhite,
  },
  detailLabels: {
    alignItems: 'center',
    gap: 2,
  },
  detailTitle: {
    ...Typography.labelSmall,
    color: Colors.frostGray,
  },
  detailSubtitle: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
  footer: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  visibility: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  visibilityText: {
    ...Typography.labelSmall,
    color: Colors.frostGray,
  },
  updateTime: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
});
