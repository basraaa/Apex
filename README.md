# Apex - Ski & Snowboard Tracker

A performance-focused skiing and snowboarding tracking app built with React Native and Expo. Apex automatically tracks your runs, provides detailed analytics, and features a beautiful modern interface inspired by Apple's design language.

## 🏔️ Features

### Core Tracking
- **Automatic Run Detection**: Uses GPS and motion sensors to detect skiing vs lift rides
- **Real-time Performance Metrics**: Speed, elevation, vertical drop, distance
- **Session Management**: Start/stop tracking with live session monitoring
- **Offline-first Design**: Records data without internet connection

### Analytics & Visualization
- **Interactive Maps**: 2D/3D maps with speed heatmaps using react-native-maps
- **Performance Charts**: Speed profiles, elevation tracking, run analysis
- **Detailed Statistics**: Session history, personal records, seasonal summaries
- **Progress Tracking**: Goals, challenges, and achievement system

### Social Features
- **Leaderboards**: Compare with friends and community
- **Challenges**: Seasonal goals and achievements
- **Data Sharing**: Export and share session data
- **Community**: Connect with other skiers and snowboarders

### Smart Integration
- **Location Services**: Automatic resort detection
- **Weather Data**: Live mountain conditions
- **Health Sync**: Calories, workout minutes, heart rate tracking
- **Background Tracking**: Continuous monitoring during sessions

## 🎨 Design System

### Season-Inspired Color Palette
- **Midnight Navy** (`#0B1D3A`) - Deep alpine night sky backgrounds
- **Charcoal Gray** (`#1E2A36`) - UI depth and neutral balance
- **Snow White** (`#F5F9FC`) - Clean contrast text and cards
- **Frost Gray** (`#DDE4EB`) - Secondary labels and dividers
- **Glacier Blue** (`#4AB0F5`) - Primary accents and speed highlights
- **Alpine Teal** (`#1FB6A6`) - Map overlays and performance graphs
- **Sunset Orange** (`#FF7A45`) - Achievements, warnings, and CTAs
- **Ice Silver** (`#C0D4E3`) - Frosted UI elements
- **Peak Purple** (`#6C63FF`) - Premium features and challenges

### Typography
- **Headers**: Bold rounded sans-serif for energy and impact
- **Body Text**: Clean sans-serif optimized for snow glare legibility
- **Performance Data**: Monospace fonts for precise metrics
- **Branding**: Heavy rounded fonts for hero statistics

### UI Elements
- **Card-based Layout**: Large rounded corners with subtle shadows
- **Gradient Overlays**: Mountain sunrise gradients (navy → teal → orange)
- **Minimal Icons**: Flat design with performance-focused iconography
- **Dark Mode Primary**: Optimized for outdoor visibility

## 🚀 Getting Started

### Prerequisites
- Node.js 18+ and npm/yarn
- Expo CLI (`npm install -g @expo/cli`)
- iOS Simulator (Mac) or Android Emulator
- Expo Go app for physical device testing

### Installation

1. **Clone and Install**
   ```bash
   git clone <repository-url>
   cd apex-ski-tracker
   npm install
   ```

2. **Start Development Server**
   ```bash
   npx expo start
   ```

3. **Run on Device/Simulator**
   - **iOS**: Press `i` or scan QR code with Camera app
   - **Android**: Press `a` or scan QR code with Expo Go app
   - **Web**: Press `w` for browser preview

### Expo Snack
View and test the app instantly in your browser or on your phone:
[Open in Expo Snack](https://snack.expo.dev/)

## 📱 App Structure

### Screens
- **Dashboard**: Today's stats, live session monitoring, recent activity
- **Maps**: Interactive 2D/3D maps with heatmaps and session replays
- **Stats**: Performance analytics, charts, and historical data
- **Social**: Leaderboards, challenges, and community features
- **Profile**: Settings, account management, and app preferences

### Key Components
- **HeroStatCard**: Animated hero statistics with gradients
- **StatCard**: Modular performance metric cards
- **LiveSessionCard**: Real-time session monitoring
- **SessionRowCard**: Session history list items
- **WeatherCard**: Mountain conditions display

### Context Providers
- **TrackingContext**: Session management and real-time data
- **DataContext**: Persistent storage and statistics
- **LocationContext**: GPS tracking and resort detection

## 🛠️ Technical Stack

- **Framework**: React Native with Expo SDK 50
- **Navigation**: React Navigation 6 (Bottom Tabs + Stack)
- **Maps**: react-native-maps with Google Maps
- **Location**: expo-location for GPS tracking
- **Sensors**: expo-sensors for motion detection
- **Storage**: AsyncStorage for offline data persistence
- **Animations**: React Native Reanimated & Animated API
- **Gradients**: expo-linear-gradient for visual effects
- **Icons**: Expo Vector Icons (Ionicons)

## 🎯 Performance Optimizations

- **Offline-first Architecture**: Local data storage with sync capability
- **Optimized Re-renders**: Context splitting and memoization
- **Efficient Location Tracking**: Smart GPS sampling and background processing
- **Memory Management**: Proper cleanup of location subscriptions
- **Battery Optimization**: Intelligent sensor fusion for activity detection

## 📊 Data Models

### Core Entities
```typescript
SkiSession {
  id: string
  date: Date
  resort?: Resort
  runs: SkiRun[]
  lifts: LiftRide[]
  totalVertical: number
  maxSpeed: number
  isActive: boolean
}

SkiRun {
  id: string
  coordinates: Coordinate[]
  elevationProfile: ElevationPoint[]
  speedProfile: SpeedPoint[]
  verticalDrop: number
  maxSpeed: number
}
```

## 🔒 Privacy & Permissions

- **Location**: Required for GPS tracking and resort detection
- **Motion**: Used for automatic activity recognition
- **Storage**: Local data persistence and session history
- **Background**: Continuous tracking during active sessions

## 🚀 Future Enhancements

- **Apple Watch Integration**: Native WatchOS companion app
- **HealthKit Sync**: Workout and health data integration
- **Resort APIs**: Live lift status and trail conditions
- **Social Features**: Friend connections and shared challenges
- **Machine Learning**: Improved automatic run detection
- **Strava Integration**: Multi-sport athlete connectivity

## 📝 Development Notes

This app was converted from a native iOS (Swift/SwiftUI) implementation to React Native for cross-platform compatibility and Expo Snack demo capabilities. The design maintains the original Apple-inspired aesthetic while leveraging React Native's component architecture.

### Key Conversion Decisions
- **Navigation**: React Navigation replaces SwiftUI NavigationView
- **Styling**: StyleSheet API replaces SwiftUI modifiers
- **State Management**: React Context replaces SwiftUI @State/@ObservableObject
- **Maps**: react-native-maps replaces MapKit
- **Location**: expo-location replaces Core Location

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🏔️ Made with ❄️ for Skiers

Apex is designed by skiers, for skiers. Whether you're carving groomers or exploring backcountry, Apex helps you track, analyze, and share your mountain adventures with precision and style.

---

**Ready to hit the slopes?** Start tracking with Apex and discover your mountain performance like never before! 🎿⛷️