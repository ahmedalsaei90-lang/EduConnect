import { ReactNode } from 'react';

interface ShellProps {
  children: ReactNode;
}

/**
 * Shell component - Main application wrapper
 * This component provides the basic layout structure for the application
 * and can be extended with navigation, sidebar, etc.
 */
function Shell({ children }: ShellProps) {
  return (
    <div className="min-h-screen bg-gray-50">
      {/* Navigation will go here */}
      <main className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 py-8">
        {children}
      </main>
    </div>
  );
}

export default Shell;
