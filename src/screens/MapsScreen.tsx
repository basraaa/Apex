import React, { useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  TouchableOpacity,
  ScrollView,
  Dimensions,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import MapView, { Polyline, PROVIDER_GOOGLE } from 'react-native-maps';

// Context
import { useData } from '../context/DataContext';
import { useTracking } from '../context/TrackingContext';

// Constants
import { Colors, getSpeedColor } from '../constants/Colors';
import { Typography, TextStyles } from '../constants/Typography';

const { width, height } = Dimensions.get('window');

export default function MapsScreen() {
  const { state: dataState } = useData();
  const { state: trackingState } = useTracking();
  const [selectedSession, setSelectedSession] = useState(null);
  const [showingHeatmap, setShowingHeatmap] = useState(true);
  const [mapType, setMapType] = useState<'standard' | 'satellite'>('satellite');

  const formatVertical = (meters: number): string => {
    const feet = meters * 3.28084;
    if (feet >= 1000) {
      return `${(feet / 1000).toFixed(1)}k ft`;
    } else {
      return `${Math.round(feet)} ft`;
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      {/* Map View */}
      <View style={styles.mapContainer}>
        <MapView
          style={styles.map}
          provider={PROVIDER_GOOGLE}
          mapType={mapType}
          initialRegion={{
            latitude: 50.1163,
            longitude: -122.9574,
            latitudeDelta: 0.01,
            longitudeDelta: 0.01,
          }}
          showsUserLocation={true}
          showsMyLocationButton={false}
        >
          {/* Render session tracks */}
          {selectedSession && selectedSession.runs.map((run, index) => (
            <Polyline
              key={`run-${index}`}
              coordinates={run.coordinates}
              strokeColor={showingHeatmap ? getSpeedColor(run.maxSpeed) : Colors.glacierBlue}
              strokeWidth={4}
              lineCap="round"
            />
          ))}
        </MapView>

        {/* Header Overlay */}
        <View style={styles.headerOverlay}>
          <Text style={[TextStyles.sectionHeader, { color: Colors.snowWhite }]}>
            Maps
          </Text>

          <View style={styles.controlButtons}>
            {/* Heatmap Toggle */}
            <TouchableOpacity
              style={[
                styles.controlButton,
                { backgroundColor: showingHeatmap ? Colors.sunsetOrange + '26' : Colors.charcoalGray + 'CC' }
              ]}
              onPress={() => setShowingHeatmap(!showingHeatmap)}
            >
              <Ionicons
                name="thermometer"
                size={20}
                color={showingHeatmap ? Colors.sunsetOrange : Colors.snowWhite}
              />
            </TouchableOpacity>

            {/* Map Type Toggle */}
            <TouchableOpacity
              style={[styles.controlButton, { backgroundColor: Colors.charcoalGray + 'CC' }]}
              onPress={() => setMapType(mapType === 'satellite' ? 'standard' : 'satellite')}
            >
              <Ionicons
                name={mapType === 'satellite' ? 'map' : 'globe'}
                size={20}
                color={Colors.glacierBlue}
              />
            </TouchableOpacity>

            {/* 3D Toggle */}
            <TouchableOpacity
              style={[styles.controlButton, { backgroundColor: Colors.charcoalGray + 'CC' }]}
            >
              <Ionicons name="cube" size={20} color={Colors.alpineTeal} />
            </TouchableOpacity>
          </View>
        </View>

        {/* Speed Legend */}
        {showingHeatmap && (
          <View style={styles.speedLegend}>
            <Text style={styles.speedLegendTitle}>Speed</Text>
            <View style={styles.speedLegendBar}>
              <View style={[styles.speedLegendSegment, { backgroundColor: Colors.speedSlow }]} />
              <View style={[styles.speedLegendSegment, { backgroundColor: Colors.speedMedium }]} />
              <View style={[styles.speedLegendSegment, { backgroundColor: Colors.speedFast }]} />
              <View style={[styles.speedLegendSegment, { backgroundColor: Colors.speedExtreme }]} />
            </View>
          </View>
        )}
      </View>

      {/* Session Selector */}
      <View style={styles.sessionSelector}>
        {/* Handle */}
        <View style={styles.handle} />

        <ScrollView contentContainerStyle={styles.sessionList}>
          {/* Current Session */}
          {trackingState.isTracking && trackingState.currentSession && (
            <TouchableOpacity
              style={styles.currentSessionCard}
              onPress={() => setSelectedSession(trackingState.currentSession)}
            >
              <View style={styles.liveIndicator}>
                <View style={styles.liveDot} />
                <Text style={styles.liveText}>LIVE SESSION</Text>
              </View>
              <Text style={styles.sessionInfo}>
                {trackingState.currentSession.runs.length} runs • {formatVertical(trackingState.currentSession.totalVertical)}
              </Text>
              <Text style={styles.viewButton}>VIEW</Text>
            </TouchableOpacity>
          )}

          {/* Recent Sessions Header */}
          <Text style={[TextStyles.sectionHeader, { color: Colors.snowWhite, marginTop: 20, marginBottom: 16 }]}>
            Recent Sessions
          </Text>

          {/* Session Cards */}
          <ScrollView horizontal showsHorizontalScrollIndicator={false}>
            <View style={styles.sessionCardsContainer}>
              {dataState.sessions.slice(0, 10).map((session) => (
                <TouchableOpacity
                  key={session.id}
                  style={styles.sessionCard}
                  onPress={() => setSelectedSession(session)}
                >
                  {/* Mini Map Preview */}
                  <View style={styles.miniMapPreview}>
                    <Ionicons name="mountain" size={20} color={Colors.glacierBlue + '60'} />
                    <View style={styles.speedDots}>
                      <View style={[styles.speedDot, { backgroundColor: Colors.glacierBlue }]} />
                      <View style={[styles.speedDot, { backgroundColor: Colors.alpineTeal }]} />
                      <View style={[styles.speedDot, { backgroundColor: Colors.sunsetOrange }]} />
                    </View>
                  </View>

                  {/* Session Details */}
                  <View style={styles.sessionCardDetails}>
                    <Text style={styles.sessionDate}>
                      {session.date.toLocaleDateString()}
                    </Text>
                    <View style={styles.sessionStats}>
                      <Text style={styles.sessionRunCount}>
                        {session.runs.length}
                      </Text>
                      <Text style={styles.sessionRunLabel}>runs</Text>
                    </View>
                    {session.resort && (
                      <Text style={styles.sessionResort} numberOfLines={1}>
                        {session.resort.name}
                      </Text>
                    )}
                  </View>
                </TouchableOpacity>
              ))}
            </View>
          </ScrollView>
        </ScrollView>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: Colors.midnightNavy,
  },
  mapContainer: {
    flex: 1,
    position: 'relative',
  },
  map: {
    flex: 1,
  },
  headerOverlay: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingTop: 8,
    paddingBottom: 20,
    backgroundColor: Colors.midnightNavy + 'E6', // 90% opacity
  },
  controlButtons: {
    flexDirection: 'row',
    gap: 12,
  },
  controlButton: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
    shadowColor: Colors.midnightNavy,
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 8,
    elevation: 4,
  },
  speedLegend: {
    position: 'absolute',
    top: 80,
    right: 20,
    backgroundColor: Colors.charcoalGray + 'E6',
    borderRadius: 8,
    padding: 8,
    alignItems: 'center',
    gap: 4,
  },
  speedLegendTitle: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
  speedLegendBar: {
    flexDirection: 'row',
    borderRadius: 2,
    overflow: 'hidden',
  },
  speedLegendSegment: {
    width: 12,
    height: 4,
  },
  sessionSelector: {
    backgroundColor: Colors.charcoalGray,
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    paddingVertical: 20,
    maxHeight: height * 0.4,
    shadowColor: Colors.midnightNavy,
    shadowOffset: { width: 0, height: -8 },
    shadowOpacity: 0.15,
    shadowRadius: 20,
    elevation: 12,
  },
  handle: {
    width: 40,
    height: 5,
    backgroundColor: Colors.iceSilver + '80',
    borderRadius: 2.5,
    alignSelf: 'center',
    marginBottom: 20,
  },
  sessionList: {
    paddingHorizontal: 20,
  },
  currentSessionCard: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: Colors.midnightNavy + '80',
    borderRadius: 16,
    padding: 16,
    borderWidth: 1,
    borderColor: '#FF4757' + '4D',
    gap: 16,
  },
  liveIndicator: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  liveDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: '#FF4757',
  },
  liveText: {
    ...Typography.labelSmall,
    fontWeight: 'bold',
    color: '#FF4757',
  },
  sessionInfo: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
    flex: 1,
  },
  viewButton: {
    ...Typography.labelMedium,
    fontWeight: '600',
    color: Colors.glacierBlue,
  },
  sessionCardsContainer: {
    flexDirection: 'row',
    gap: 16,
    paddingRight: 20,
  },
  sessionCard: {
    width: 140,
    backgroundColor: Colors.charcoalGray,
    borderRadius: 16,
    padding: 12,
    shadowColor: Colors.midnightNavy,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.08,
    shadowRadius: 8,
    elevation: 4,
    gap: 12,
  },
  miniMapPreview: {
    height: 90,
    backgroundColor: Colors.midnightNavy + '80',
    borderRadius: 12,
    justifyContent: 'center',
    alignItems: 'center',
    gap: 4,
  },
  speedDots: {
    flexDirection: 'row',
    gap: 2,
  },
  speedDot: {
    width: 4,
    height: 4,
    borderRadius: 2,
  },
  sessionCardDetails: {
    gap: 6,
  },
  sessionDate: {
    ...Typography.titleSmall,
    color: Colors.snowWhite,
  },
  sessionStats: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 4,
  },
  sessionRunCount: {
    ...Typography.labelMedium,
    fontWeight: '600',
    color: Colors.glacierBlue,
  },
  sessionRunLabel: {
    ...Typography.labelSmall,
    color: Colors.frostGray,
  },
  sessionResort: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
});
