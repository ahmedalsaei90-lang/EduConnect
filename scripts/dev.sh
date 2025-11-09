#!/bin/bash
# Development server startup script for Unix/Linux/Mac

set -e

echo "Starting EduConnect Development Server..."
echo ""

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "Installing dependencies..."
    npm install
    echo ""
fi

# Start the development server
echo "Starting Vite development server..."
npm run dev
