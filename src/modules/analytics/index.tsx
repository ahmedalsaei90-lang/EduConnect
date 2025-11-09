import { Navigate, Route, Routes } from 'react-router-dom';

import AnalyticsDashboard from './components/AnalyticsDashboard';

function AnalyticsModule() {
  return (
    <Routes>
      <Route path="/" element={<AnalyticsDashboard />} />
      <Route path="*" element={<Navigate to="/analytics" replace />} />
    </Routes>
  );
}

export default AnalyticsModule;
