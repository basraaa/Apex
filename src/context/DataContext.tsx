import React, { createContext, useContext, useReducer, ReactNode, useEffect } from 'react';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { SkiSession } from './TrackingContext';

// Types
export interface TotalStats {
  totalSessions: number;
  totalRuns: number;
  totalVertical: number; // meters
  totalDistance: number; // meters
  totalTime: number; // seconds
  maxSpeed: number; // km/h
  totalCalories: number;
  averageRunsPerSession: number;
  averageVerticalPerSession: number; // meters
}

// State
interface DataState {
  sessions: SkiSession[];
  isLoading: boolean;
  error: string | null;
}

// Actions
type DataAction =
  | { type: 'SET_LOADING'; payload: boolean }
  | { type: 'SET_ERROR'; payload: string | null }
  | { type: 'SET_SESSIONS'; payload: SkiSession[] }
  | { type: 'ADD_SESSION'; payload: SkiSession }
  | { type: 'UPDATE_SESSION'; payload: SkiSession }
  | { type: 'DELETE_SESSION'; payload: string };

// Initial state
const initialState: DataState = {
  sessions: [],
  isLoading: false,
  error: null,
};

// Reducer
function dataReducer(state: DataState, action: DataAction): DataState {
  switch (action.type) {
    case 'SET_LOADING':
      return { ...state, isLoading: action.payload };

    case 'SET_ERROR':
      return { ...state, error: action.payload };

    case 'SET_SESSIONS':
      return { ...state, sessions: action.payload, isLoading: false };

    case 'ADD_SESSION':
      const newSessions = [action.payload, ...state.sessions]
        .sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime());
      return { ...state, sessions: newSessions };

    case 'UPDATE_SESSION':
      return {
        ...state,
        sessions: state.sessions.map(session =>
          session.id === action.payload.id ? action.payload : session
        ),
      };

    case 'DELETE_SESSION':
      return {
        ...state,
        sessions: state.sessions.filter(session => session.id !== action.payload),
      };

    default:
      return state;
  }
}

// Context
interface DataContextType {
  state: DataState;
  saveSession: (session: SkiSession) => Promise<void>;
  deleteSession: (sessionId: string) => Promise<void>;
  getTotalStats: () => TotalStats;
  getTodayStats: () => TotalStats;
  getSessionsForDateRange: (startDate: Date, endDate: Date) => SkiSession[];
}

const DataContext = createContext<DataContextType | undefined>(undefined);

// Storage keys
const STORAGE_KEY = 'apex_ski_sessions';

// Provider
export function DataProvider({ children }: { children: ReactNode }) {
  const [state, dispatch] = useReducer(dataReducer, initialState);

  // Load sessions from storage on mount
  useEffect(() => {
    loadSessions();
  }, []);

  const loadSessions = async () => {
    try {
      dispatch({ type: 'SET_LOADING', payload: true });
      const storedSessions = await AsyncStorage.getItem(STORAGE_KEY);
      
      if (storedSessions) {
        const sessions: SkiSession[] = JSON.parse(storedSessions).map((session: any) => ({
          ...session,
          date: new Date(session.date),
          startTime: new Date(session.startTime),
          endTime: session.endTime ? new Date(session.endTime) : undefined,
          runs: session.runs.map((run: any) => ({
            ...run,
            startTime: new Date(run.startTime),
            endTime: new Date(run.endTime),
          })),
          lifts: session.lifts.map((lift: any) => ({
            ...lift,
            startTime: new Date(lift.startTime),
            endTime: new Date(lift.endTime),
          })),
        }));
        
        dispatch({ type: 'SET_SESSIONS', payload: sessions });
      } else {
        dispatch({ type: 'SET_SESSIONS', payload: [] });
      }
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to load sessions' });
      dispatch({ type: 'SET_SESSIONS', payload: [] });
    }
  };

  const saveSessions = async (sessions: SkiSession[]) => {
    try {
      await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(sessions));
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to save sessions' });
    }
  };

  const saveSession = async (session: SkiSession) => {
    try {
      const existingIndex = state.sessions.findIndex(s => s.id === session.id);
      
      if (existingIndex >= 0) {
        dispatch({ type: 'UPDATE_SESSION', payload: session });
        const updatedSessions = state.sessions.map(s => 
          s.id === session.id ? session : s
        );
        await saveSessions(updatedSessions);
      } else {
        dispatch({ type: 'ADD_SESSION', payload: session });
        const newSessions = [session, ...state.sessions];
        await saveSessions(newSessions);
      }
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to save session' });
    }
  };

  const deleteSession = async (sessionId: string) => {
    try {
      dispatch({ type: 'DELETE_SESSION', payload: sessionId });
      const updatedSessions = state.sessions.filter(s => s.id !== sessionId);
      await saveSessions(updatedSessions);
    } catch (error) {
      dispatch({ type: 'SET_ERROR', payload: 'Failed to delete session' });
    }
  };

  const getTotalStats = (): TotalStats => {
    const sessions = state.sessions;
    const totalSessions = sessions.length;
    const totalRuns = sessions.reduce((sum, session) => sum + session.runs.length, 0);
    const totalVertical = sessions.reduce((sum, session) => sum + session.totalVertical, 0);
    const totalDistance = sessions.reduce((sum, session) => sum + session.totalDistance, 0);
    const totalTime = sessions.reduce((sum, session) => {
      const endTime = session.endTime || new Date();
      return sum + (endTime.getTime() - session.startTime.getTime()) / 1000;
    }, 0);
    const maxSpeed = sessions.reduce((max, session) => Math.max(max, session.maxSpeed), 0);
    const totalCalories = sessions.reduce((sum, session) => sum + session.caloriesBurned, 0);

    return {
      totalSessions,
      totalRuns,
      totalVertical,
      totalDistance,
      totalTime,
      maxSpeed,
      totalCalories,
      averageRunsPerSession: totalSessions > 0 ? totalRuns / totalSessions : 0,
      averageVerticalPerSession: totalSessions > 0 ? totalVertical / totalSessions : 0,
    };
  };

  const getTodayStats = (): TotalStats => {
    const today = new Date();
    const startOfDay = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    const endOfDay = new Date(startOfDay.getTime() + 24 * 60 * 60 * 1000);
    
    const todaySessions = getSessionsForDateRange(startOfDay, endOfDay);
    
    const totalSessions = todaySessions.length;
    const totalRuns = todaySessions.reduce((sum, session) => sum + session.runs.length, 0);
    const totalVertical = todaySessions.reduce((sum, session) => sum + session.totalVertical, 0);
    const totalDistance = todaySessions.reduce((sum, session) => sum + session.totalDistance, 0);
    const totalTime = todaySessions.reduce((sum, session) => {
      const endTime = session.endTime || new Date();
      return sum + (endTime.getTime() - session.startTime.getTime()) / 1000;
    }, 0);
    const maxSpeed = todaySessions.reduce((max, session) => Math.max(max, session.maxSpeed), 0);
    const totalCalories = todaySessions.reduce((sum, session) => sum + session.caloriesBurned, 0);

    return {
      totalSessions,
      totalRuns,
      totalVertical,
      totalDistance,
      totalTime,
      maxSpeed,
      totalCalories,
      averageRunsPerSession: totalSessions > 0 ? totalRuns / totalSessions : 0,
      averageVerticalPerSession: totalSessions > 0 ? totalVertical / totalSessions : 0,
    };
  };

  const getSessionsForDateRange = (startDate: Date, endDate: Date): SkiSession[] => {
    return state.sessions.filter(session => {
      const sessionDate = new Date(session.date);
      return sessionDate >= startDate && sessionDate <= endDate;
    });
  };

  const value: DataContextType = {
    state,
    saveSession,
    deleteSession,
    getTotalStats,
    getTodayStats,
    getSessionsForDateRange,
  };

  return (
    <DataContext.Provider value={value}>
      {children}
    </DataContext.Provider>
  );
}

// Hook
export function useData() {
  const context = useContext(DataContext);
  if (context === undefined) {
    throw new Error('useData must be used within a DataProvider');
  }
  return context;
}
