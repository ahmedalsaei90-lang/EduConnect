import { Navigate, Route, Routes } from 'react-router-dom';

import ForgotPassword from './components/ForgotPassword';
import Login from './components/Login';
import Signup from './components/Signup';

function AuthModule() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route path="/signup" element={<Signup />} />
      <Route path="/forgot-password" element={<ForgotPassword />} />
      <Route path="/" element={<Navigate to="/auth/login" replace />} />
    </Routes>
  );
}

export default AuthModule;
