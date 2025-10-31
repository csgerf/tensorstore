@echo off
REM Build TensorStore with vcpkg
REM
REM This script demonstrates how to build TensorStore using vcpkg for dependency management.
REM
REM Prerequisites:
REM   - vcpkg installed (https://github.com/microsoft/vcpkg)
REM   - CMake 3.24 or later
REM   - Visual Studio 2019 or later (or other C++17 compatible compiler)
REM
REM Usage:
REM   build-with-vcpkg.bat [build-type] [triplet] [features]
REM
REM Examples:
REM   build-with-vcpkg.bat Release x64-windows
REM   build-with-vcpkg.bat Debug x64-windows tests
REM   build-with-vcpkg.bat Release x64-windows-static "tests;blosc"

setlocal EnableDelayedExpansion

REM Default values
set BUILD_TYPE=%1
if "%BUILD_TYPE%"=="" set BUILD_TYPE=Release

set TRIPLET=%2
if "%TRIPLET%"=="" set TRIPLET=x64-windows

set FEATURES=%3
set BUILD_DIR=build-vcpkg-%BUILD_TYPE%

echo ======================================
echo Building TensorStore with vcpkg
echo ======================================
echo.

REM Check if VCPKG_ROOT is set
if "%VCPKG_ROOT%"=="" (
    echo [ERROR] VCPKG_ROOT environment variable is not set!
    echo Please set it to your vcpkg installation directory:
    echo   set VCPKG_ROOT=C:\path\to\vcpkg
    echo.
    exit /b 1
)

REM Check if vcpkg exists
if not exist "%VCPKG_ROOT%\scripts\buildsystems\vcpkg.cmake" (
    echo [ERROR] vcpkg toolchain file not found at:
    echo   %VCPKG_ROOT%\scripts\buildsystems\vcpkg.cmake
    echo Please ensure vcpkg is properly installed and VCPKG_ROOT is set correctly
    echo.
    exit /b 1
)

echo [INFO] Build Configuration:
echo   Build Type: %BUILD_TYPE%
echo   Triplet: %TRIPLET%
if not "%FEATURES%"=="" (
    echo   Features: %FEATURES%
) else (
    echo   Features: none
)
echo   Build Directory: %BUILD_DIR%
echo   vcpkg Root: %VCPKG_ROOT%
echo.

REM Prepare CMake arguments
set CMAKE_ARGS=-B %BUILD_DIR% -S . -DCMAKE_TOOLCHAIN_FILE=%VCPKG_ROOT%\scripts\buildsystems\vcpkg.cmake -DCMAKE_BUILD_TYPE=%BUILD_TYPE% -DVCPKG_TARGET_TRIPLET=%TRIPLET% -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

REM Add features if specified
if not "%FEATURES%"=="" (
    set CMAKE_ARGS=%CMAKE_ARGS% -DVCPKG_MANIFEST_FEATURES=%FEATURES%
    echo [INFO] Enabling features: %FEATURES%
)

REM Configure CMake
echo [INFO] Configuring CMake...
cmake %CMAKE_ARGS%
if errorlevel 1 (
    echo [ERROR] CMake configuration failed
    exit /b 1
)

echo.
echo [INFO] Building TensorStore...
cmake --build %BUILD_DIR% --config %BUILD_TYPE%
if errorlevel 1 (
    echo [ERROR] Build failed
    exit /b 1
)

echo.
echo ======================================
echo [INFO] Build complete!
echo ======================================
echo Build artifacts are in: %BUILD_DIR%
echo.
echo To install, run:
echo   cmake --install %BUILD_DIR%
echo.
echo To run tests (if enabled), run:
echo   cd %BUILD_DIR% ^&^& ctest -C %BUILD_TYPE%
echo.

endlocal
