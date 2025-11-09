import { configureStore } from '@reduxjs/toolkit';
import { TypedUseSelectorHook, useDispatch, useSelector } from 'react-redux';

import appReducer from './slices/appSlice';
import assignmentReducer from './slices/assignmentSlice';
import authReducer from './slices/authSlice';
import classroomReducer from './slices/classroomSlice';

// Import additional slices (to be created)
// import userReducer from './slices/userSlice';

export const store = configureStore({
  reducer: {
    app: appReducer,
    auth: authReducer,
    classroom: classroomReducer,
    assignment: assignmentReducer,
    // user: userReducer,
  },
  middleware: (getDefaultMiddleware) =>
    getDefaultMiddleware({
      serializableCheck: {
        // Ignore these action types
        ignoredActions: ['auth/setUser'],
        // Ignore these paths in the state
        ignoredPaths: ['auth.user'],
      },
    }),
  devTools: import.meta.env.DEV,
});

// Infer the `RootState` and `AppDispatch` types from the store itself
export type RootState = ReturnType<typeof store.getState>;
export type AppDispatch = typeof store.dispatch;

// Export typed hooks for usage throughout the app
export const useAppDispatch: () => AppDispatch = useDispatch;
export const useAppSelector: TypedUseSelectorHook<RootState> = useSelector;

export default store;
