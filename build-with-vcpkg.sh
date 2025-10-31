#!/bin/bash
# Build TensorStore with vcpkg
#
# This script demonstrates how to build TensorStore using vcpkg for dependency management.
#
# Prerequisites:
#   - vcpkg installed (https://github.com/microsoft/vcpkg)
#   - CMake 3.24 or later
#   - C++17 compatible compiler
#
# Usage:
#   ./build-with-vcpkg.sh [build-type] [features]
#
# Examples:
#   ./build-with-vcpkg.sh Release
#   ./build-with-vcpkg.sh Debug tests
#   ./build-with-vcpkg.sh Release "tests;blosc;avif"

set -e  # Exit on error

# Default values
BUILD_TYPE="${1:-Release}"
FEATURES="${2:-}"
BUILD_DIR="build-vcpkg-${BUILD_TYPE}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if VCPKG_ROOT is set
if [ -z "$VCPKG_ROOT" ]; then
    echo_error "VCPKG_ROOT environment variable is not set!"
    echo_info "Please set it to your vcpkg installation directory:"
    echo_info "  export VCPKG_ROOT=/path/to/vcpkg"
    exit 1
fi

# Check if vcpkg exists
if [ ! -f "$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake" ]; then
    echo_error "vcpkg toolchain file not found at: $VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
    echo_info "Please ensure vcpkg is properly installed and VCPKG_ROOT is set correctly"
    exit 1
fi

echo_info "Building TensorStore with vcpkg"
echo_info "  Build Type: $BUILD_TYPE"
echo_info "  Features: ${FEATURES:-none}"
echo_info "  Build Directory: $BUILD_DIR"
echo_info "  vcpkg Root: $VCPKG_ROOT"
echo ""

# Configure CMake
CMAKE_ARGS=(
    -B "$BUILD_DIR"
    -S .
    -DCMAKE_TOOLCHAIN_FILE="$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
    -DCMAKE_BUILD_TYPE="$BUILD_TYPE"
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
)

# Add features if specified
if [ -n "$FEATURES" ]; then
    CMAKE_ARGS+=(-DVCPKG_MANIFEST_FEATURES="$FEATURES")
    echo_info "Enabling features: $FEATURES"
fi

# Detect number of processors for parallel builds
if command -v nproc >/dev/null 2>&1; then
    NPROC=$(nproc)
elif command -v sysctl >/dev/null 2>&1; then
    NPROC=$(sysctl -n hw.ncpu)
else
    NPROC=4
fi

echo_info "Configuring CMake..."
cmake "${CMAKE_ARGS[@]}"

echo ""
echo_info "Building TensorStore (using $NPROC parallel jobs)..."
cmake --build "$BUILD_DIR" --config "$BUILD_TYPE" -j "$NPROC"

echo ""
echo_info "Build complete!"
echo_info "Build artifacts are in: $BUILD_DIR"
echo ""
echo_info "To install, run:"
echo_info "  cmake --install $BUILD_DIR"
echo ""
echo_info "To run tests (if enabled), run:"
echo_info "  cd $BUILD_DIR && ctest"
