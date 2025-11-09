@echo off
REM Production build script for Windows

echo Building EduConnect for Production...
echo.

REM Run linter
echo Running linter...
call npm run lint
if errorlevel 1 (
    echo Linting failed! Please fix errors before building.
    exit /b 1
)
echo.

REM Run type check
echo Running type check...
call npm run type-check
if errorlevel 1 (
    echo Type checking failed! Please fix errors before building.
    exit /b 1
)
echo.

REM Run tests
echo Running tests...
call npm test -- --run
if errorlevel 1 (
    echo Tests failed! Please fix errors before building.
    exit /b 1
)
echo.

REM Build the project
echo Building project...
call npm run build
if errorlevel 1 (
    echo Build failed!
    exit /b 1
)

echo.
echo Build completed successfully!
echo Output directory: dist/
