import React, { useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  StyleSheet,
  TouchableOpacity,
  Switch,
  Alert,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradientWrapperWrapper } from '../components/LinearGradientWrapperWrapper';

// Context
import { useData } from '../context/DataContext';

// Constants
import { Colors, Gradients } from '../constants/Colors';
import { Typography, TextStyles } from '../constants/Typography';

interface SettingItem {
  id: string;
  title: string;
  subtitle?: string;
  icon: keyof typeof Ionicons.glyphMap;
  type: 'toggle' | 'action' | 'navigation';
  value?: boolean;
  onPress?: () => void;
  onToggle?: (value: boolean) => void;
}

export default function ProfileScreen() {
  const { getTotalStats } = useData();
  const totalStats = getTotalStats();

  // Settings state
  const [settings, setSettings] = useState({
    notifications: true,
    autoTracking: true,
    healthKitSync: false,
    locationServices: true,
    darkMode: true,
  });

  const formatVertical = (meters: number): string => {
    const feet = meters * 3.28084;
    if (feet >= 1000) {
      return `${(feet / 1000).toFixed(1)}k ft`;
    } else {
      return `${Math.round(feet)} ft`;
    }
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

  const handleToggleSetting = (key: string, value: boolean) => {
    setSettings(prev => ({ ...prev, [key]: value }));
  };

  const handleExportData = () => {
    Alert.alert(
      'Export Data',
      'Export your ski data to share or backup.',
      [
        { text: 'Cancel', style: 'cancel' },
        { text: 'Export', onPress: () => console.log('Exporting data...') },
      ]
    );
  };

  const handleDeleteData = () => {
    Alert.alert(
      'Delete All Data',
      'This will permanently delete all your ski sessions and cannot be undone.',
      [
        { text: 'Cancel', style: 'cancel' },
        { text: 'Delete', style: 'destructive', onPress: () => console.log('Deleting data...') },
      ]
    );
  };

  const settingsData: SettingItem[] = [
    {
      id: 'notifications',
      title: 'Push Notifications',
      subtitle: 'Session alerts and achievements',
      icon: 'notifications',
      type: 'toggle',
      value: settings.notifications,
      onToggle: (value) => handleToggleSetting('notifications', value),
    },
    {
      id: 'autoTracking',
      title: 'Auto Tracking',
      subtitle: 'Automatically detect skiing activity',
      icon: 'play-circle',
      type: 'toggle',
      value: settings.autoTracking,
      onToggle: (value) => handleToggleSetting('autoTracking', value),
    },
    {
      id: 'healthKit',
      title: 'HealthKit Sync',
      subtitle: 'Sync workouts and calories',
      icon: 'fitness',
      type: 'toggle',
      value: settings.healthKitSync,
      onToggle: (value) => handleToggleSetting('healthKitSync', value),
    },
    {
      id: 'location',
      title: 'Location Services',
      subtitle: 'GPS tracking and resort detection',
      icon: 'location',
      type: 'toggle',
      value: settings.locationServices,
      onToggle: (value) => handleToggleSetting('locationServices', value),
    },
  ];

  const accountData: SettingItem[] = [
    {
      id: 'premium',
      title: 'Apex Premium',
      subtitle: 'Unlock advanced features',
      icon: 'diamond',
      type: 'navigation',
      onPress: () => console.log('Premium upgrade'),
    },
    {
      id: 'export',
      title: 'Export Data',
      subtitle: 'Backup your ski sessions',
      icon: 'download',
      type: 'action',
      onPress: handleExportData,
    },
    {
      id: 'privacy',
      title: 'Privacy Policy',
      subtitle: 'How we protect your data',
      icon: 'shield-checkmark',
      type: 'navigation',
      onPress: () => console.log('Privacy policy'),
    },
    {
      id: 'support',
      title: 'Support',
      subtitle: 'Get help and report issues',
      icon: 'help-circle',
      type: 'navigation',
      onPress: () => console.log('Support'),
    },
    {
      id: 'delete',
      title: 'Delete All Data',
      subtitle: 'Permanently remove all sessions',
      icon: 'trash',
      type: 'action',
      onPress: handleDeleteData,
    },
  ];

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView
        style={styles.scrollView}
        contentContainerStyle={styles.scrollContent}
        showsVerticalScrollIndicator={false}
      >
        {/* Profile Header */}
        <View style={styles.profileHeader}>
          <LinearGradientWrapper
            colors={Gradients.primary}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={styles.profileGradient}
          >
            <View style={styles.avatarContainer}>
              <View style={styles.avatar}>
                <Ionicons name="person" size={40} color={Colors.glacierBlue} />
              </View>
              <TouchableOpacity style={styles.editButton}>
                <Ionicons name="pencil" size={16} color={Colors.snowWhite} />
              </TouchableOpacity>
            </View>

            <View style={styles.profileInfo}>
              <Text style={styles.profileName}>Ski Enthusiast</Text>
              <Text style={styles.profileSubtitle}>Apex Skier since 2024</Text>
            </View>

            <TouchableOpacity style={styles.shareProfileButton}>
              <Ionicons name="share-outline" size={20} color={Colors.snowWhite} />
            </TouchableOpacity>
          </LinearGradientWrapper>
        </View>

        {/* Stats Summary */}
        <View style={styles.statsSection}>
          <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
            Season Summary
          </Text>

          <View style={styles.statsGrid}>
            <View style={styles.statItem}>
              <Text style={styles.statValue}>{totalStats.totalSessions}</Text>
              <Text style={styles.statLabel}>Sessions</Text>
            </View>
            <View style={styles.statItem}>
              <Text style={styles.statValue}>{totalStats.totalRuns}</Text>
              <Text style={styles.statLabel}>Runs</Text>
            </View>
            <View style={styles.statItem}>
              <Text style={styles.statValue}>{formatVertical(totalStats.totalVertical)}</Text>
              <Text style={styles.statLabel}>Vertical</Text>
            </View>
            <View style={styles.statItem}>
              <Text style={styles.statValue}>{Math.round(totalStats.maxSpeed)}</Text>
              <Text style={styles.statLabel}>Max Speed</Text>
            </View>
          </View>
        </View>

        {/* Settings Section */}
        <View style={styles.section}>
          <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
            Settings
          </Text>

          <View style={styles.settingsGroup}>
            {settingsData.map((setting) => (
              <SettingRow key={setting.id} setting={setting} />
            ))}
          </View>
        </View>

        {/* Account Section */}
        <View style={styles.section}>
          <Text style={[TextStyles.sectionHeader, styles.sectionTitle]}>
            Account
          </Text>

          <View style={styles.settingsGroup}>
            {accountData.map((setting) => (
              <SettingRow key={setting.id} setting={setting} />
            ))}
          </View>
        </View>

        {/* App Info */}
        <View style={styles.appInfo}>
          <Text style={styles.appVersion}>Apex v1.0.0</Text>
          <Text style={styles.appSubtitle}>Made with ❄️ for skiers</Text>
        </View>

        <View style={{ height: 100 }} />
      </ScrollView>
    </SafeAreaView>
  );
}

interface SettingRowProps {
  setting: SettingItem;
}

function SettingRow({ setting }: SettingRowProps) {
  return (
    <TouchableOpacity
      style={styles.settingRow}
      onPress={setting.onPress}
      disabled={setting.type === 'toggle'}
      activeOpacity={0.7}
    >
      <View style={styles.settingLeft}>
        <View style={[
          styles.settingIcon,
          { backgroundColor: setting.id === 'delete' ? Colors.error + '26' : Colors.glacierBlue + '26' }
        ]}>
          <Ionicons
            name={setting.icon}
            size={20}
            color={setting.id === 'delete' ? Colors.error : Colors.glacierBlue}
          />
        </View>
        <View style={styles.settingInfo}>
          <Text style={[
            styles.settingTitle,
            { color: setting.id === 'delete' ? Colors.error : Colors.snowWhite }
          ]}>
            {setting.title}
          </Text>
          {setting.subtitle && (
            <Text style={styles.settingSubtitle}>{setting.subtitle}</Text>
          )}
        </View>
      </View>

      <View style={styles.settingRight}>
        {setting.type === 'toggle' ? (
          <Switch
            value={setting.value}
            onValueChange={setting.onToggle}
            trackColor={{
              false: Colors.charcoalGray,
              true: Colors.glacierBlue + '80',
            }}
            thumbColor={setting.value ? Colors.glacierBlue : Colors.iceSilver}
          />
        ) : setting.type === 'navigation' ? (
          <Ionicons name="chevron-forward" size={16} color={Colors.iceSilver} />
        ) : null}
      </View>
    </TouchableOpacity>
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

  // Profile Header
  profileHeader: {
    borderRadius: 20,
    overflow: 'hidden',
    marginBottom: 32,
  },
  profileGradient: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 24,
    gap: 16,
  },
  avatarContainer: {
    position: 'relative',
  },
  avatar: {
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: Colors.snowWhite + '1A',
    justifyContent: 'center',
    alignItems: 'center',
  },
  editButton: {
    position: 'absolute',
    bottom: 0,
    right: 0,
    width: 28,
    height: 28,
    borderRadius: 14,
    backgroundColor: Colors.sunsetOrange,
    justifyContent: 'center',
    alignItems: 'center',
    borderWidth: 2,
    borderColor: Colors.snowWhite,
  },
  profileInfo: {
    flex: 1,
  },
  profileName: {
    ...Typography.headlineSmall,
    color: Colors.snowWhite,
    marginBottom: 4,
  },
  profileSubtitle: {
    ...Typography.labelMedium,
    color: Colors.snowWhite + 'CC',
  },
  shareProfileButton: {
    padding: 8,
  },

  // Stats Section
  statsSection: {
    marginBottom: 32,
  },
  sectionTitle: {
    color: Colors.snowWhite,
    marginBottom: 16,
  },
  statsGrid: {
    flexDirection: 'row',
    backgroundColor: Colors.charcoalGray,
    borderRadius: 16,
    padding: 20,
  },
  statItem: {
    flex: 1,
    alignItems: 'center',
    gap: 8,
  },
  statValue: {
    ...Typography.titleLarge,
    color: Colors.glacierBlue,
    fontWeight: '600',
  },
  statLabel: {
    ...Typography.labelSmall,
    color: Colors.frostGray,
  },

  // Settings
  section: {
    marginBottom: 32,
  },
  settingsGroup: {
    backgroundColor: Colors.charcoalGray,
    borderRadius: 16,
    overflow: 'hidden',
  },
  settingRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 20,
    paddingVertical: 16,
    borderBottomWidth: 1,
    borderBottomColor: Colors.midnightNavy + '4D',
  },
  settingLeft: {
    flexDirection: 'row',
    alignItems: 'center',
    flex: 1,
    gap: 16,
  },
  settingIcon: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
  },
  settingInfo: {
    flex: 1,
  },
  settingTitle: {
    ...Typography.titleMedium,
    color: Colors.snowWhite,
    marginBottom: 2,
  },
  settingSubtitle: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  settingRight: {
    marginLeft: 16,
  },

  // App Info
  appInfo: {
    alignItems: 'center',
    paddingVertical: 20,
    gap: 4,
  },
  appVersion: {
    ...Typography.labelMedium,
    color: Colors.frostGray,
  },
  appSubtitle: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
});
