import { ReactNode } from 'react';

import Header from './layout/Header';

interface ShellProps {
  children: ReactNode;
}

/**
 * Shell component - Main application wrapper
 * This component provides the basic layout structure for the application
 * with navigation header and main content area
 */
function Shell({ children }: ShellProps) {
  return (
    <div className="min-h-screen bg-gray-50">
      <Header />
      <main className="mx-auto max-w-7xl px-4 py-8 sm:px-6 lg:px-8">{children}</main>
    </div>
  );
}

export default Shell;
