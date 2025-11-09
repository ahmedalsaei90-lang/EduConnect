@echo off
REM Development server startup script for Windows

echo Starting EduConnect Development Server...
echo.

REM Check if node_modules exists
if not exist "node_modules" (
    echo Installing dependencies...
    call npm install
    echo.
)

REM Start the development server
echo Starting Vite development server...
npm run dev
