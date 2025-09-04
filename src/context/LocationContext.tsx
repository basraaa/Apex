import React, { createContext, useContext, useReducer, ReactNode, useEffect } from 'react';
import * as Location from 'expo-location';

// Types
export interface Resort {
  id: string;
  name: string;
  location: { latitude: number; longitude: number };
  trailMap?: string;
}

export interface WeatherData {
  temperature: number; // Celsius
  windSpeed: number; // km/h
  windDirection: string;
  visibility: number; // km
  snowfall: number; // cm in last 24h
  snowBase: number; // cm
  condition: string;
  lastUpdated: Date;
}

// State
interface LocationState {
  currentLocation: Location.LocationObject | null;
  currentResort: Resort | null;
  weatherData: WeatherData | null;
  locationPermission: Location.PermissionStatus | null;
  isLocationServicesEnabled: boolean;
  isLoading: boolean;
  error: string | null;
}

// Actions
type LocationAction =
  | { type: 'SET_LOADING'; payload: boolean }
  | { type: 'SET_ERROR'; payload: string | null }
  | { type: 'SET_LOCATION'; payload: Location.LocationObject }
  | { type: 'SET_RESORT'; payload: Resort | null }
  | { type: 'SET_WEATHER'; payload: WeatherData | null }
  | { type: 'SET_PERMISSION'; payload: Location.PermissionStatus }
  | { type: 'SET_LOCATION_SERVICES'; payload: boolean };

// Initial state
const initialState: LocationState = {
  currentLocation: null,
  currentResort: null,
  weatherData: null,
  locationPermission: null,
  isLocationServicesEnabled: false,
  isLoading: false,
  error: null,
};

// Known ski resorts for demo
const KNOWN_RESORTS: Resort[] = [
  {
    id: '1',
    name: 'Whistler Blackcomb',
    location: { latitude: 50.1163, longitude: -122.9574 },
  },
  {
    id: '2',
    name: 'Vail',
    location: { latitude: 39.6403, longitude: -106.3742 },
  },
  {
    id: '3',
    name: 'Aspen Snowmass',
    location: { latitude: 39.2081, longitude: -106.9456 },
  },
  {
    id: '4',
    name: 'Park City',
    location: { latitude: 40.6514, longitude: -111.5079 },
  },
];

// Reducer
function locationReducer(state: LocationState, action: LocationAction): LocationState {
  switch (action.type) {
    case 'SET_LOADING':
      return { ...state, isLoading: action.payload };

    case 'SET_ERROR':
      return { ...state, error: action.payload };

    case 'SET_LOCATION':
      return { ...state, currentLocation: action.payload };

    case 'SET_RESORT':
      return { ...state, currentResort: action.payload };

    case 'SET_WEATHER':
      return { ...state, weatherData: action.payload };

    case 'SET_PERMISSION':
      return { ...state, locationPermission: action.payload };

    case 'SET_LOCATION_SERVICES':
      return { ...state, isLocationServicesEnabled: action.payload };

    default:
      return state;
  }
}

// Context
interface LocationContextType {
  state: LocationState;
  requestLocationPermission: () => Promise<boolean>;
  getCurrentLocation: () => Promise<void>;
  detectNearbyResort: () => Promise<void>;
  startLocationTracking: () => Promise<void>;
  stopLocationTracking: () => void;
}

const LocationContext = createContext<LocationContextType | undefined>(undefined);

// Provider
export function LocationProvider({ children }: { children: ReactNode }) {
  const [state, dispatch] = useReducer(locationReducer, initialState);
  let locationSubscription: Location.LocationSubscription | null = null;

  useEffect(() => {
    checkLocationServices();
    requestLocationPermission();
  }, []);

  const checkLocationServices = async () => {
    try {
      const enabled = await Location.hasServicesEnabledAsync();
      dispatch({ type: 'SET_LOCATION_SERVICES', payload: enabled });
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to check location services' });
    }
  };

  const requestLocationPermission = async (): Promise<boolean> => {
    try {
      const { status } = await Location.requestForegroundPermissionsAsync();
      dispatch({ type: 'SET_PERMISSION', payload: status });
      
      if (status === 'granted') {
        getCurrentLocation();
        return true;
      }
      return false;
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to request location permission' });
      return false;
    }
  };

  const getCurrentLocation = async () => {
    try {
      if (state.locationPermission !== 'granted') {
        const hasPermission = await requestLocationPermission();
        if (!hasPermission) return;
      }

      dispatch({ type: 'SET_LOADING', payload: true });
      
      const location = await Location.getCurrentPositionAsync({
        accuracy: Location.Accuracy.High,
      });
      
      dispatch({ type: 'SET_LOCATION', payload: location });
      dispatch({ type: 'SET_LOADING', payload: false });
      
      // Try to detect nearby resort
      detectNearbyResort();
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to get current location' });
      dispatch({ type: 'SET_LOADING', payload: false });
    }
  };

  const detectNearbyResort = async () => {
    if (!state.currentLocation) return;

    try {
      const { latitude, longitude } = state.currentLocation.coords;
      
      // Find nearest resort within 10km
      let nearestResort: Resort | null = null;
      let minDistance = Infinity;

      for (const resort of KNOWN_RESORTS) {
        const distance = calculateDistance(
          latitude,
          longitude,
          resort.location.latitude,
          resort.location.longitude
        );

        if (distance < 10 && distance < minDistance) { // Within 10km
          minDistance = distance;
          nearestResort = resort;
        }
      }

      dispatch({ type: 'SET_RESORT', payload: nearestResort });

      // Load mock weather data if resort found
      if (nearestResort) {
        const mockWeather: WeatherData = {
          temperature: -8,
          windSpeed: 15,
          windDirection: 'NW',
          visibility: 10,
          snowfall: 5,
          snowBase: 180,
          condition: 'Light Snow',
          lastUpdated: new Date(),
        };
        dispatch({ type: 'SET_WEATHER', payload: mockWeather });
      }
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to detect nearby resort' });
    }
  };

  const startLocationTracking = async () => {
    try {
      if (state.locationPermission !== 'granted') {
        const hasPermission = await requestLocationPermission();
        if (!hasPermission) return;
      }

      locationSubscription = await Location.watchPositionAsync(
        {
          accuracy: Location.Accuracy.High,
          timeInterval: 5000, // 5 seconds
          distanceInterval: 10, // 10 meters
        },
        (location) => {
          dispatch({ type: 'SET_LOCATION', payload: location });
        }
      );
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to start location tracking' });
    }
  };

  const stopLocationTracking = () => {
    if (locationSubscription) {
      locationSubscription.remove();
      locationSubscription = null;
    }
  };

  // Helper function to calculate distance between two coordinates
  const calculateDistance = (lat1: number, lon1: number, lat2: number, lon2: number): number => {
    const R = 6371; // Earth's radius in kilometers
    const dLat = (lat2 - lat1) * (Math.PI / 180);
    const dLon = (lon2 - lon1) * (Math.PI / 180);
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * (Math.PI / 180)) * Math.cos(lat2 * (Math.PI / 180)) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  };

  const value: LocationContextType = {
    state,
    requestLocationPermission,
    getCurrentLocation,
    detectNearbyResort,
    startLocationTracking,
    stopLocationTracking,
  };

  return (
    <LocationContext.Provider value={value}>
      {children}
    </LocationContext.Provider>
  );
}

// Hook
export function useLocation() {
  const context = useContext(LocationContext);
  if (context === undefined) {
    throw new Error('useLocation must be used within a LocationProvider');
  }
  return context;
}
