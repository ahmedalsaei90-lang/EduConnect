import { lazy, Suspense, useEffect } from 'react';
import { Navigate, Route, Routes } from 'react-router-dom';

import LoadingSpinner from './components/common/LoadingSpinner';
import ProtectedRoute from './components/common/ProtectedRoute';
import Shell from './components/Shell';
import { useAppDispatch } from './store';
import { initializeAuthListener } from './store/slices/authSlice';

// Lazy load modules for code splitting
const AuthModule = lazy(() => import('./modules/auth'));
const DashboardModule = lazy(() => import('./modules/dashboard'));
const ClassroomModule = lazy(() => import('./modules/classroom'));
const AssignmentsModule = lazy(() => import('./modules/assignments'));
const ResourcesModule = lazy(() => import('./modules/resources'));
const AnalyticsModule = lazy(() => import('./modules/analytics'));

function App() {
  const dispatch = useAppDispatch();

  useEffect(() => {
    // Initialize auth state listener
    const subscription = initializeAuthListener(dispatch);

    return () => {
      subscription.unsubscribe();
    };
  }, [dispatch]);

  return (
    <Shell>
      <Suspense fallback={<LoadingSpinner />}>
        <Routes>
          <Route path="/" element={<Navigate to="/dashboard" replace />} />
          <Route path="/auth/*" element={<AuthModule />} />
          <Route
            path="/dashboard/*"
            element={
              <ProtectedRoute>
                <DashboardModule />
              </ProtectedRoute>
            }
          />
          <Route
            path="/classroom/*"
            element={
              <ProtectedRoute>
                <ClassroomModule />
              </ProtectedRoute>
            }
          />
          <Route
            path="/assignments/*"
            element={
              <ProtectedRoute>
                <AssignmentsModule />
              </ProtectedRoute>
            }
          />
          <Route
            path="/resources/*"
            element={
              <ProtectedRoute>
                <ResourcesModule />
              </ProtectedRoute>
            }
          />
          <Route
            path="/analytics/*"
            element={
              <ProtectedRoute>
                <AnalyticsModule />
              </ProtectedRoute>
            }
          />
          <Route path="*" element={<Navigate to="/dashboard" replace />} />
        </Routes>
      </Suspense>
    </Shell>
  );
}

export default App;
