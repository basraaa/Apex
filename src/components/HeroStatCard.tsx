import React, { useEffect, useRef } from 'react';
import {
  View,
  Text,
  StyleSheet,
  Animated,
  Dimensions,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradientWrapper } from './LinearGradientWrapper';

// Constants
import { Colors } from '../constants/Colors';
import { Typography, TextStyles } from '../constants/Typography';

interface HeroStatCardProps {
  title: string;
  value: string;
  subtitle: string;
  icon: keyof typeof Ionicons.glyphMap;
  gradient: string[];
  isAnimated?: boolean;
}

const { width } = Dimensions.get('window');

export function HeroStatCard({
  title,
  value,
  subtitle,
  icon,
  gradient,
  isAnimated = false,
}: HeroStatCardProps) {
  const scaleAnim = useRef(new Animated.Value(0.8)).current;
  const opacityAnim = useRef(new Animated.Value(0)).current;
  const offsetAnim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    // Entry animation
    Animated.parallel([
      Animated.spring(scaleAnim, {
        toValue: 1,
        useNativeDriver: true,
        tension: 50,
        friction: 8,
      }),
      Animated.timing(opacityAnim, {
        toValue: 1,
        duration: 800,
        useNativeDriver: true,
      }),
    ]).start();

    // Floating animation for icon
    if (isAnimated) {
      const floatingAnimation = Animated.loop(
        Animated.sequence([
          Animated.timing(offsetAnim, {
            toValue: 10,
            duration: 3000,
            useNativeDriver: true,
          }),
          Animated.timing(offsetAnim, {
            toValue: 0,
            duration: 3000,
            useNativeDriver: true,
          }),
        ])
      );
      floatingAnimation.start();
    }
  }, [isAnimated]);

  return (
    <Animated.View
      style={[
        styles.container,
        {
          transform: [{ scale: scaleAnim }],
          opacity: opacityAnim,
        },
      ]}
    >
      <LinearGradientWrapper
        colors={gradient}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={styles.gradient}
      >
        {/* Icon with floating animation */}
        <Animated.View
          style={[
            styles.iconContainer,
            {
              transform: [{ translateX: offsetAnim }],
            },
          ]}
        >
          <View style={styles.iconBackground}>
            <Ionicons name={icon} size={32} color={Colors.snowWhite} />
          </View>
        </Animated.View>

        {/* Main content */}
        <View style={styles.content}>
          <Animated.Text
            style={[
              styles.value,
              {
                transform: [{ scale: scaleAnim }],
                opacity: opacityAnim,
              },
            ]}
          >
            {value}
          </Animated.Text>

          <View style={styles.labels}>
            <Text style={styles.title}>{title}</Text>
            <Text style={styles.subtitle}>{subtitle}</Text>
          </View>
        </View>
      </LinearGradientWrapper>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  container: {
    borderRadius: 24,
    overflow: 'hidden',
    shadowColor: Colors.glacierBlue,
    shadowOffset: { width: 0, height: 12 },
    shadowOpacity: 0.25,
    shadowRadius: 20,
    elevation: 12,
  },
  gradient: {
    paddingHorizontal: 32,
    paddingVertical: 32,
    minHeight: 240,
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  iconContainer: {
    marginBottom: 20,
  },
  iconBackground: {
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: Colors.snowWhite + '1A', // 10% opacity
    justifyContent: 'center',
    alignItems: 'center',
  },
  content: {
    alignItems: 'center',
    gap: 12,
  },
  value: {
    ...Typography.performanceLarge,
    color: Colors.snowWhite,
    textAlign: 'center',
    textShadowColor: 'rgba(0, 0, 0, 0.3)',
    textShadowOffset: { width: 0, height: 2 },
    textShadowRadius: 4,
  },
  labels: {
    alignItems: 'center',
    gap: 4,
  },
  title: {
    ...Typography.titleLarge,
    color: Colors.snowWhite + 'E6', // 90% opacity
    textAlign: 'center',
  },
  subtitle: {
    ...Typography.labelMedium,
    color: Colors.snowWhite + 'B3', // 70% opacity
    textAlign: 'center',
  },
});
