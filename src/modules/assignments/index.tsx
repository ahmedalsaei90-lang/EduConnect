import { Navigate, Route, Routes } from 'react-router-dom';

import AssignmentDetail from './components/AssignmentDetail';
import AssignmentList from './components/AssignmentList';
import CreateAssignment from './components/CreateAssignment';

function AssignmentsModule() {
  return (
    <Routes>
      <Route path="/" element={<AssignmentList />} />
      <Route path="/create" element={<CreateAssignment />} />
      <Route path="/:id" element={<AssignmentDetail />} />
      <Route path="*" element={<Navigate to="/assignments" replace />} />
    </Routes>
  );
}

export default AssignmentsModule;
