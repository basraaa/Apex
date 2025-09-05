import React from 'react';
import { View, ViewStyle } from 'react-native';

// Try to import expo-linear-gradient, fallback to View if it fails
let LinearGradient: any;
let isLinearGradientAvailable = false;

try {
  const expoLinearGradient = require('expo-linear-gradient');
  LinearGradient = expoLinearGradient.LinearGradient;
  isLinearGradientAvailable = true;
} catch (error) {
  console.warn('expo-linear-gradient not available, using fallback View component');
  isLinearGradientAvailable = false;
}

interface LinearGradientWrapperProps {
  colors: string[];
  start?: { x: number; y: number };
  end?: { x: number; y: number };
  style?: ViewStyle;
  children?: React.ReactNode;
}

export function LinearGradientWrapper({
  colors,
  start,
  end,
  style,
  children,
}: LinearGradientWrapperProps) {
  // If LinearGradient is available, use it
  if (isLinearGradientAvailable && LinearGradient) {
    return (
      <LinearGradient
        colors={colors}
        start={start || { x: 0, y: 0 }}
        end={end || { x: 1, y: 1 }}
        style={style}
      >
        {children}
      </LinearGradient>
    );
  }

  // Fallback to a solid color View using the first color
  const fallbackStyle: ViewStyle = {
    ...style,
    backgroundColor: colors[0] || '#000000',
  };

  return <View style={fallbackStyle}>{children}</View>;
}
