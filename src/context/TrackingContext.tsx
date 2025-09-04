import React, { createContext, useContext, useReducer, ReactNode } from 'react';

// Types
export interface SkiRun {
  id: string;
  sessionId: string;
  startTime: Date;
  endTime: Date;
  trailName?: string;
  difficulty: 'beginner' | 'intermediate' | 'advanced' | 'expert' | 'terrain';
  coordinates: Array<{ latitude: number; longitude: number }>;
  elevationProfile: Array<{ timestamp: Date; elevation: number; coordinate: { latitude: number; longitude: number } }>;
  speedProfile: Array<{ timestamp: Date; speed: number; coordinate: { latitude: number; longitude: number } }>;
  verticalDrop: number; // meters
  distance: number; // meters
  maxSpeed: number; // km/h
  averageSpeed: number; // km/h
  topElevation: number; // meters
  bottomElevation: number; // meters
}

export interface LiftRide {
  id: string;
  sessionId: string;
  startTime: Date;
  endTime: Date;
  liftName?: string;
  liftType: 'chairlift' | 'gondola' | 'tbar' | 'surface' | 'funicular' | 'carpet';
  coordinates: Array<{ latitude: number; longitude: number }>;
  verticalGain: number; // meters
  distance: number; // meters
  bottomElevation: number; // meters
  topElevation: number; // meters
}

export interface SkiSession {
  id: string;
  date: Date;
  resort?: {
    id: string;
    name: string;
    location: { latitude: number; longitude: number };
  };
  startTime: Date;
  endTime?: Date;
  runs: SkiRun[];
  lifts: LiftRide[];
  totalVertical: number; // meters
  totalDistance: number; // meters
  maxSpeed: number; // km/h
  averageSpeed: number; // km/h
  caloriesBurned: number;
  workoutMinutes: number;
  isActive: boolean;
}

export type ActivityType = 'unknown' | 'skiing' | 'lift' | 'stationary';

// State
interface TrackingState {
  isTracking: boolean;
  currentSession: SkiSession | null;
  currentActivity: ActivityType;
  currentSpeed: number; // km/h
  currentElevation: number; // meters
  sessionStats: {
    totalRuns: number;
    totalVertical: number;
    totalDistance: number;
    maxSpeed: number;
    averageSpeed: number;
    skiingTime: number;
    liftTime: number;
    caloriesBurned: number;
  };
}

// Actions
type TrackingAction =
  | { type: 'START_TRACKING'; payload: SkiSession }
  | { type: 'STOP_TRACKING' }
  | { type: 'UPDATE_ACTIVITY'; payload: ActivityType }
  | { type: 'UPDATE_SPEED'; payload: number }
  | { type: 'UPDATE_ELEVATION'; payload: number }
  | { type: 'ADD_RUN'; payload: SkiRun }
  | { type: 'ADD_LIFT'; payload: LiftRide }
  | { type: 'UPDATE_SESSION_STATS'; payload: Partial<TrackingState['sessionStats']> };

// Initial state
const initialState: TrackingState = {
  isTracking: false,
  currentSession: null,
  currentActivity: 'unknown',
  currentSpeed: 0,
  currentElevation: 0,
  sessionStats: {
    totalRuns: 0,
    totalVertical: 0,
    totalDistance: 0,
    maxSpeed: 0,
    averageSpeed: 0,
    skiingTime: 0,
    liftTime: 0,
    caloriesBurned: 0,
  },
};

// Reducer
function trackingReducer(state: TrackingState, action: TrackingAction): TrackingState {
  switch (action.type) {
    case 'START_TRACKING':
      return {
        ...state,
        isTracking: true,
        currentSession: action.payload,
        currentActivity: 'unknown',
      };

    case 'STOP_TRACKING':
      return {
        ...state,
        isTracking: false,
        currentSession: state.currentSession ? {
          ...state.currentSession,
          endTime: new Date(),
          isActive: false,
        } : null,
        currentActivity: 'unknown',
      };

    case 'UPDATE_ACTIVITY':
      return {
        ...state,
        currentActivity: action.payload,
      };

    case 'UPDATE_SPEED':
      return {
        ...state,
        currentSpeed: action.payload,
        sessionStats: {
          ...state.sessionStats,
          maxSpeed: Math.max(state.sessionStats.maxSpeed, action.payload),
        },
      };

    case 'UPDATE_ELEVATION':
      return {
        ...state,
        currentElevation: action.payload,
      };

    case 'ADD_RUN':
      return {
        ...state,
        currentSession: state.currentSession ? {
          ...state.currentSession,
          runs: [...state.currentSession.runs, action.payload],
          totalVertical: state.currentSession.totalVertical + action.payload.verticalDrop,
          totalDistance: state.currentSession.totalDistance + action.payload.distance,
          maxSpeed: Math.max(state.currentSession.maxSpeed, action.payload.maxSpeed),
        } : null,
        sessionStats: {
          ...state.sessionStats,
          totalRuns: state.sessionStats.totalRuns + 1,
          totalVertical: state.sessionStats.totalVertical + action.payload.verticalDrop,
          totalDistance: state.sessionStats.totalDistance + action.payload.distance,
        },
      };

    case 'ADD_LIFT':
      return {
        ...state,
        currentSession: state.currentSession ? {
          ...state.currentSession,
          lifts: [...state.currentSession.lifts, action.payload],
        } : null,
      };

    case 'UPDATE_SESSION_STATS':
      return {
        ...state,
        sessionStats: {
          ...state.sessionStats,
          ...action.payload,
        },
      };

    default:
      return state;
  }
}

// Context
interface TrackingContextType {
  state: TrackingState;
  startTracking: () => void;
  stopTracking: () => void;
  updateActivity: (activity: ActivityType) => void;
  updateSpeed: (speed: number) => void;
  updateElevation: (elevation: number) => void;
  addRun: (run: SkiRun) => void;
  addLift: (lift: LiftRide) => void;
}

const TrackingContext = createContext<TrackingContextType | undefined>(undefined);

// Provider
export function TrackingProvider({ children }: { children: ReactNode }) {
  const [state, dispatch] = useReducer(trackingReducer, initialState);

  const startTracking = () => {
    const newSession: SkiSession = {
      id: Date.now().toString(),
      date: new Date(),
      startTime: new Date(),
      runs: [],
      lifts: [],
      totalVertical: 0,
      totalDistance: 0,
      maxSpeed: 0,
      averageSpeed: 0,
      caloriesBurned: 0,
      workoutMinutes: 0,
      isActive: true,
    };
    dispatch({ type: 'START_TRACKING', payload: newSession });
  };

  const stopTracking = () => {
    dispatch({ type: 'STOP_TRACKING' });
  };

  const updateActivity = (activity: ActivityType) => {
    dispatch({ type: 'UPDATE_ACTIVITY', payload: activity });
  };

  const updateSpeed = (speed: number) => {
    dispatch({ type: 'UPDATE_SPEED', payload: speed });
  };

  const updateElevation = (elevation: number) => {
    dispatch({ type: 'UPDATE_ELEVATION', payload: elevation });
  };

  const addRun = (run: SkiRun) => {
    dispatch({ type: 'ADD_RUN', payload: run });
  };

  const addLift = (lift: LiftRide) => {
    dispatch({ type: 'ADD_LIFT', payload: lift });
  };

  const value: TrackingContextType = {
    state,
    startTracking,
    stopTracking,
    updateActivity,
    updateSpeed,
    updateElevation,
    addRun,
    addLift,
  };

  return (
    <TrackingContext.Provider value={value}>
      {children}
    </TrackingContext.Provider>
  );
}

// Hook
export function useTracking() {
  const context = useContext(TrackingContext);
  if (context === undefined) {
    throw new Error('useTracking must be used within a TrackingProvider');
  }
  return context;
}
