import { Suspense, lazy } from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';

import LoadingSpinner from './components/common/LoadingSpinner';
import Shell from './components/Shell';

// Lazy load modules for code splitting
const AuthModule = lazy(() => import('./modules/auth'));
const DashboardModule = lazy(() => import('./modules/dashboard'));
const ClassroomModule = lazy(() => import('./modules/classroom'));
const AssignmentsModule = lazy(() => import('./modules/assignments'));
const ResourcesModule = lazy(() => import('./modules/resources'));
const AnalyticsModule = lazy(() => import('./modules/analytics'));

function App() {
  return (
    <Shell>
      <Suspense fallback={<LoadingSpinner />}>
        <Routes>
          <Route path="/" element={<Navigate to="/dashboard" replace />} />
          <Route path="/auth/*" element={<AuthModule />} />
          <Route path="/dashboard/*" element={<DashboardModule />} />
          <Route path="/classroom/*" element={<ClassroomModule />} />
          <Route path="/assignments/*" element={<AssignmentsModule />} />
          <Route path="/resources/*" element={<ResourcesModule />} />
          <Route path="/analytics/*" element={<AnalyticsModule />} />
          <Route path="*" element={<Navigate to="/dashboard" replace />} />
        </Routes>
      </Suspense>
    </Shell>
  );
}

export default App;
