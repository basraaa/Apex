import { Platform } from 'react-native';

// Font family constants
const FontFamily = {
  // System fonts optimized for readability
  rounded: Platform.select({
    ios: 'System',
    android: 'sans-serif',
    default: 'System',
  }),
  regular: Platform.select({
    ios: 'System',
    android: 'sans-serif',
    default: 'System',
  }),
  monospace: Platform.select({
    ios: 'Menlo',
    android: 'monospace',
    default: 'monospace',
  }),
};

// Typography scale matching SwiftUI design
export const Typography = {
  // Display (Large headings, hero text) - Bold Rounded Sans-Serif
  displayLarge: {
    fontFamily: FontFamily.rounded,
    fontSize: 57,
    fontWeight: '800' as const,
    lineHeight: 64,
  },
  displayMedium: {
    fontFamily: FontFamily.rounded,
    fontSize: 45,
    fontWeight: '800' as const,
    lineHeight: 52,
  },
  displaySmall: {
    fontFamily: FontFamily.rounded,
    fontSize: 36,
    fontWeight: '700' as const,
    lineHeight: 44,
  },

  // Headlines (Section headers, important text) - Bold Rounded for Energy
  headlineLarge: {
    fontFamily: FontFamily.rounded,
    fontSize: 32,
    fontWeight: '700' as const,
    lineHeight: 40,
  },
  headlineMedium: {
    fontFamily: FontFamily.rounded,
    fontSize: 28,
    fontWeight: '700' as const,
    lineHeight: 36,
  },
  headlineSmall: {
    fontFamily: FontFamily.rounded,
    fontSize: 24,
    fontWeight: '700' as const,
    lineHeight: 32,
  },

  // Titles (Card titles, list headers) - Clean Sans-Serif for Legibility
  titleLarge: {
    fontFamily: FontFamily.regular,
    fontSize: 22,
    fontWeight: '600' as const,
    lineHeight: 28,
  },
  titleMedium: {
    fontFamily: FontFamily.regular,
    fontSize: 16,
    fontWeight: '600' as const,
    lineHeight: 24,
  },
  titleSmall: {
    fontFamily: FontFamily.regular,
    fontSize: 14,
    fontWeight: '500' as const,
    lineHeight: 20,
  },

  // Body (Main content, descriptions) - Clean Sans-Serif for Snow Glare Legibility
  bodyLarge: {
    fontFamily: FontFamily.regular,
    fontSize: 16,
    fontWeight: '400' as const,
    lineHeight: 24,
  },
  bodyMedium: {
    fontFamily: FontFamily.regular,
    fontSize: 14,
    fontWeight: '400' as const,
    lineHeight: 20,
  },
  bodySmall: {
    fontFamily: FontFamily.regular,
    fontSize: 12,
    fontWeight: '400' as const,
    lineHeight: 16,
  },

  // Labels (UI labels, captions) - Clean and Readable
  labelLarge: {
    fontFamily: FontFamily.regular,
    fontSize: 14,
    fontWeight: '500' as const,
    lineHeight: 20,
  },
  labelMedium: {
    fontFamily: FontFamily.regular,
    fontSize: 12,
    fontWeight: '500' as const,
    lineHeight: 16,
  },
  labelSmall: {
    fontFamily: FontFamily.regular,
    fontSize: 11,
    fontWeight: '500' as const,
    lineHeight: 16,
  },

  // Monospace (Stats, numbers, data) - Performance Data
  monoLarge: {
    fontFamily: FontFamily.monospace,
    fontSize: 16,
    fontWeight: '600' as const,
    lineHeight: 24,
  },
  monoMedium: {
    fontFamily: FontFamily.monospace,
    fontSize: 14,
    fontWeight: '500' as const,
    lineHeight: 20,
  },
  monoSmall: {
    fontFamily: FontFamily.monospace,
    fontSize: 12,
    fontWeight: '500' as const,
    lineHeight: 16,
  },

  // Special (Branding, hero stats) - Bold Rounded for Impact
  heroStat: {
    fontFamily: FontFamily.rounded,
    fontSize: 48,
    fontWeight: '800' as const,
    lineHeight: 56,
  },
  brandTitle: {
    fontFamily: FontFamily.rounded,
    fontSize: 28,
    fontWeight: '900' as const,
    lineHeight: 36,
    letterSpacing: -0.5,
  },

  // Performance stats - Extra emphasis for key metrics
  performanceLarge: {
    fontFamily: FontFamily.rounded,
    fontSize: 40,
    fontWeight: '800' as const,
    lineHeight: 48,
  },
  performanceMedium: {
    fontFamily: FontFamily.rounded,
    fontSize: 32,
    fontWeight: '700' as const,
    lineHeight: 40,
  },
};

// Text style presets for common use cases
export const TextStyles = {
  // Hero text for main dashboard stats
  heroStat: {
    ...Typography.heroStat,
    letterSpacing: -1.0,
  },

  // Large numbers and important metrics
  largeStat: {
    ...Typography.displayMedium,
    letterSpacing: -0.5,
  },

  // Section headers
  sectionHeader: {
    ...Typography.headlineMedium,
  },

  // Card titles
  cardTitle: {
    ...Typography.titleLarge,
  },

  // Main body text
  body: {
    ...Typography.bodyLarge,
  },

  // Secondary information
  caption: {
    ...Typography.labelMedium,
  },

  // Monospace stats
  monoStat: {
    ...Typography.monoLarge,
  },

  // Button text
  buttonPrimary: {
    ...Typography.titleMedium,
    fontWeight: '600' as const,
  },

  buttonSecondary: {
    ...Typography.titleMedium,
    fontWeight: '500' as const,
  },
};
