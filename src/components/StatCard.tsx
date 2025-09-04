import React, { useEffect, useRef } from 'react';
import {
  View,
  Text,
  StyleSheet,
  Animated,
  Dimensions,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';

// Constants
import { Colors, Gradients } from '../constants/Colors';
import { Typography } from '../constants/Typography';

interface StatCardProps {
  title: string;
  value: string;
  subtitle: string;
  icon: keyof typeof Ionicons.glyphMap;
  color: string;
  size?: 'small' | 'medium' | 'large';
}

const { width } = Dimensions.get('window');

export function StatCard({
  title,
  value,
  subtitle,
  icon,
  color,
  size = 'medium',
}: StatCardProps) {
  const scaleAnim = useRef(new Animated.Value(0.95)).current;
  const opacityAnim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    // Entry animation with slight delay for staggered effect
    const delay = Math.random() * 200;
    
    setTimeout(() => {
      Animated.parallel([
        Animated.spring(scaleAnim, {
          toValue: 1,
          useNativeDriver: true,
          tension: 60,
          friction: 8,
        }),
        Animated.timing(opacityAnim, {
          toValue: 1,
          duration: 600,
          useNativeDriver: true,
        }),
      ]).start();
    }, delay);
  }, []);

  const getCardHeight = () => {
    switch (size) {
      case 'small': return 100;
      case 'medium': return 120;
      case 'large': return 140;
      default: return 120;
    }
  };

  const getIconSize = () => {
    switch (size) {
      case 'small': return 20;
      case 'medium': return 24;
      case 'large': return 28;
      default: return 24;
    }
  };

  const getValueFont = () => {
    switch (size) {
      case 'small': return Typography.titleLarge;
      case 'medium': return Typography.displaySmall;
      case 'large': return Typography.performanceMedium;
      default: return Typography.displaySmall;
    }
  };

  return (
    <Animated.View
      style={[
        styles.container,
        {
          height: getCardHeight(),
          flex: size === 'medium' ? 1 : undefined,
          width: size === 'large' ? (width - 52) / 2 : undefined, // 52 = horizontal padding + gap
          transform: [{ scale: scaleAnim }],
          opacity: opacityAnim,
        },
      ]}
    >
      {/* Header with icon */}
      <View style={styles.header}>
        <View style={[styles.iconContainer, { backgroundColor: color + '26' }]}>
          <Ionicons name={icon} size={getIconSize()} color={color} />
        </View>
      </View>

      {/* Content */}
      <View style={styles.content}>
        <Text
          style={[
            getValueFont(),
            styles.value,
            { color: Colors.snowWhite },
          ]}
          numberOfLines={1}
          adjustsFontSizeToFit
          minimumFontScale={0.8}
        >
          {value}
        </Text>

        <View style={styles.labels}>
          <Text style={styles.title} numberOfLines={1}>
            {title}
          </Text>
          <Text style={styles.subtitle} numberOfLines={1}>
            {subtitle}
          </Text>
        </View>
      </View>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  container: {
    backgroundColor: Colors.charcoalGray,
    borderRadius: 20,
    padding: 20,
    shadowColor: Colors.midnightNavy,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.08,
    shadowRadius: 12,
    elevation: 4,
    // Icy surface gradient effect
    borderWidth: 1,
    borderColor: Colors.iceSilver + '1A', // 10% opacity
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 16,
  },
  iconContainer: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
  },
  content: {
    flex: 1,
    justifyContent: 'space-between',
  },
  value: {
    fontWeight: 'bold',
    marginBottom: 6,
  },
  labels: {
    gap: 2,
  },
  title: {
    ...Typography.labelLarge,
    color: Colors.frostGray,
  },
  subtitle: {
    ...Typography.labelSmall,
    color: Colors.iceSilver,
  },
});
