import { Routes, Route } from 'react-router-dom';

// Placeholder component for Auth module
function AuthModule() {
  return (
    <Routes>
      <Route path="/login" element={<div>Login Page - To be implemented</div>} />
      <Route path="/signup" element={<div>Signup Page - To be implemented</div>} />
      <Route path="/forgot-password" element={<div>Forgot Password - To be implemented</div>} />
    </Routes>
  );
}

export default AuthModule;
