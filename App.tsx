import React from 'react';
import { StatusBar } from 'expo-status-bar';
import { NavigationContainer } from '@react-navigation/native';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import { StyleSheet, View } from 'react-native';

// Screens
import DashboardScreen from './src/screens/DashboardScreen';
import MapsScreen from './src/screens/MapsScreen';
import StatsScreen from './src/screens/StatsScreen';
import SocialScreen from './src/screens/SocialScreen';
import ProfileScreen from './src/screens/ProfileScreen';

// Context Providers
import { TrackingProvider } from './src/context/TrackingContext';
import { DataProvider } from './src/context/DataContext';
import { LocationProvider } from './src/context/LocationContext';

// Theme
import { Colors } from './src/constants/Colors';

const Tab = createBottomTabNavigator();

export default function App() {
  return (
    <SafeAreaProvider>
      <LocationProvider>
        <TrackingProvider>
          <DataProvider>
            <NavigationContainer>
              <View style={styles.container}>
                <StatusBar style="light" backgroundColor={Colors.midnightNavy} />
                <Tab.Navigator
                  screenOptions={({ route }) => ({
                    tabBarIcon: ({ focused, color, size }) => {
                      let iconName: keyof typeof Ionicons.glyphMap;

                      switch (route.name) {
                        case 'Dashboard':
                          iconName = focused ? 'mountain' : 'mountain-outline';
                          break;
                        case 'Maps':
                          iconName = focused ? 'map' : 'map-outline';
                          break;
                        case 'Stats':
                          iconName = focused ? 'stats-chart' : 'stats-chart-outline';
                          break;
                        case 'Social':
                          iconName = focused ? 'people' : 'people-outline';
                          break;
                        case 'Profile':
                          iconName = focused ? 'person-circle' : 'person-circle-outline';
                          break;
                        default:
                          iconName = 'help-outline';
                      }

                      return <Ionicons name={iconName} size={size} color={color} />;
                    },
                    tabBarActiveTintColor: Colors.glacierBlue,
                    tabBarInactiveTintColor: Colors.iceSilver,
                    tabBarStyle: {
                      backgroundColor: Colors.charcoalGray,
                      borderTopColor: Colors.iceSilver + '30',
                      borderTopWidth: 1,
                      paddingTop: 8,
                      paddingBottom: 8,
                      height: 70,
                    },
                    tabBarLabelStyle: {
                      fontSize: 12,
                      fontWeight: '500',
                      marginTop: 4,
                    },
                    headerShown: false,
                  })}
                >
                  <Tab.Screen name="Dashboard" component={DashboardScreen} />
                  <Tab.Screen name="Maps" component={MapsScreen} />
                  <Tab.Screen name="Stats" component={StatsScreen} />
                  <Tab.Screen name="Social" component={SocialScreen} />
                  <Tab.Screen name="Profile" component={ProfileScreen} />
                </Tab.Navigator>
              </View>
            </NavigationContainer>
          </DataProvider>
        </TrackingProvider>
      </LocationProvider>
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: Colors.midnightNavy,
  },
});
