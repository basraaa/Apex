// Season-Inspired Color Palette (Precise Hex Values)

export const Colors = {
  // Primary Backgrounds
  midnightNavy: '#0B1D3A', // Deep alpine night sky
  charcoalGray: '#1E2A36', // Neutral balance, UI depth

  // Primary Text & Cards
  snowWhite: '#F5F9FC', // Clean snow contrast
  frostGray: '#DDE4EB', // Secondary labels, subtle dividers

  // Accents (Performance & Data)
  glacierBlue: '#4AB0F5', // Cold speed highlights
  alpineTeal: '#1FB6A6', // Map overlays, graphs
  sunsetOrange: '#FF7A45', // Achievements, warnings, buttons

  // Optional Secondary Accents
  iceSilver: '#C0D4E3', // Frosted UI elements
  peakPurple: '#6C63FF', // Seasonal challenges, premium highlights

  // Semantic Colors
  success: '#1FB6A6',
  warning: '#FF7A45',
  error: '#FF4757',
  info: '#4AB0F5',

  // Trail Difficulty Colors
  trailGreen: '#2ECC71',
  trailBlue: '#4AB0F5',
  trailBlack: '#0B1D3A',
  trailDoubleBlack: '#2C2C2C',
  trailTerrain: '#FF7A45',

  // Speed/Performance Colors (Heatmap Style)
  speedSlow: '#4AB0F5', // Cold speed highlights
  speedMedium: '#1FB6A6', // Map overlays, graphs
  speedFast: '#FF7A45', // Achievements, warnings
  speedExtreme: '#FF4757', // Extreme speed warning

  // Utility Colors
  divider: '#C0D4E3' + '4D', // 30% opacity
  overlay: '#0B1D3A' + 'CC', // 80% opacity
  surfaceElevated: '#C0D4E3' + '1A', // 10% opacity
};

// Gradient definitions for React Native
export const Gradients = {
  // Primary brand gradient (Alpine Teal → Glacier Blue)
  primary: [Colors.alpineTeal, Colors.glacierBlue],
  
  // Performance gradient (Glacier Blue → Alpine Teal → Sunset Orange)
  performance: [Colors.glacierBlue, Colors.alpineTeal, Colors.sunsetOrange],
  
  // Mountain sunrise gradient (Midnight Navy → Alpine Teal → Sunset Orange)
  mountainSunrise: [Colors.midnightNavy, Colors.alpineTeal, Colors.sunsetOrange],
  
  // Icy surface gradient (Snow White → Ice Silver)
  icySurface: [Colors.snowWhite + '0D', Colors.iceSilver + '1A'], // 5% and 10% opacity
  
  // Premium gradient (Peak Purple → Sunset Orange)
  premium: [Colors.peakPurple, Colors.sunsetOrange],
};

// Typography colors for different contexts
export const TextColors = {
  primary: Colors.snowWhite,
  secondary: Colors.frostGray,
  tertiary: Colors.iceSilver,
  accent: Colors.glacierBlue,
  warning: Colors.sunsetOrange,
  success: Colors.alpineTeal,
  error: Colors.error,
};

// Helper function to get speed color
export const getSpeedColor = (speed: number): string => {
  if (speed < 15) return Colors.speedSlow;
  if (speed < 35) return Colors.speedMedium;
  if (speed < 60) return Colors.speedFast;
  return Colors.speedExtreme;
};

// Helper function to get trail difficulty color
export const getTrailDifficultyColor = (difficulty: string): string => {
  switch (difficulty.toLowerCase()) {
    case 'beginner':
    case 'green':
      return Colors.trailGreen;
    case 'intermediate':
    case 'blue':
      return Colors.trailBlue;
    case 'advanced':
    case 'black':
      return Colors.trailBlack;
    case 'expert':
    case 'double-black':
      return Colors.trailDoubleBlack;
    case 'terrain':
      return Colors.trailTerrain;
    default:
      return Colors.trailBlue;
  }
};
