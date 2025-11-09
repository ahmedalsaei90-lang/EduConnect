import { Route, Routes } from 'react-router-dom';

import DashboardHome from './components/DashboardHome';

function DashboardModule() {
  return (
    <Routes>
      <Route path="/" element={<DashboardHome />} />
    </Routes>
  );
}

export default DashboardModule;
