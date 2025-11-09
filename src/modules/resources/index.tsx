import { Navigate, Route, Routes } from 'react-router-dom';

import ResourcesList from './components/ResourcesList';

function ResourcesModule() {
  return (
    <Routes>
      <Route path="/" element={<ResourcesList />} />
      <Route path="*" element={<Navigate to="/resources" replace />} />
    </Routes>
  );
}

export default ResourcesModule;
