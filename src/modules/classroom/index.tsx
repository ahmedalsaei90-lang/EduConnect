import { Navigate, Route, Routes } from 'react-router-dom';

import ClassroomDetail from './components/ClassroomDetail';
import ClassroomList from './components/ClassroomList';
import CreateClassroom from './components/CreateClassroom';
import LiveClassInterface from './components/LiveClassInterface';

function ClassroomModule() {
  return (
    <Routes>
      <Route path="/" element={<ClassroomList />} />
      <Route path="/create" element={<CreateClassroom />} />
      <Route path="/:id" element={<ClassroomDetail />} />
      <Route path="/:id/live" element={<LiveClassInterface />} />
      <Route path="*" element={<Navigate to="/classroom" replace />} />
    </Routes>
  );
}

export default ClassroomModule;
