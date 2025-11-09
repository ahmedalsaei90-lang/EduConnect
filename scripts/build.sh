#!/bin/bash
# Production build script for Unix/Linux/Mac

set -e

echo "Building EduConnect for Production..."
echo ""

# Run linter
echo "Running linter..."
npm run lint
echo ""

# Run type check
echo "Running type check..."
npm run type-check
echo ""

# Run tests
echo "Running tests..."
npm test -- --run
echo ""

# Build the project
echo "Building project..."
npm run build

echo ""
echo "Build completed successfully!"
echo "Output directory: dist/"
