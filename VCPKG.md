# Building TensorStore with vcpkg

This document describes how to build TensorStore using [vcpkg](https://github.com/microsoft/vcpkg) as the dependency manager.

## Overview

TensorStore can be built using vcpkg to manage its dependencies. This provides a standardized way to obtain and build all required libraries across different platforms (Windows, Linux, macOS).

**Note:** CMake support for TensorStore is currently a work in progress. The primary build system is Bazel. vcpkg integration is provided for users who prefer CMake-based workflows.

## Prerequisites

1. **vcpkg**: Install vcpkg by following the [official instructions](https://github.com/microsoft/vcpkg#getting-started)
2. **CMake**: Version 3.24 or later
3. **C++ Compiler**: C++17 compliant compiler (GCC 7+, Clang 5+, MSVC 2019+)

## Quick Start

### 1. Install vcpkg

```bash
# Clone vcpkg repository
git clone https://github.com/microsoft/vcpkg.git
cd vcpkg

# Bootstrap vcpkg
./bootstrap-vcpkg.sh  # Linux/macOS
# or
.\bootstrap-vcpkg.bat  # Windows
```

### 2. Set Environment Variable

```bash
# Linux/macOS
export VCPKG_ROOT=/path/to/vcpkg

# Windows (PowerShell)
$env:VCPKG_ROOT="C:\path\to\vcpkg"

# Windows (CMD)
set VCPKG_ROOT=C:\path\to\vcpkg
```

### 3. Build TensorStore with vcpkg

```bash
# Navigate to TensorStore directory
cd /path/to/tensorstore

# Configure with CMake (vcpkg will automatically install dependencies)
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DCMAKE_BUILD_TYPE=Release

# Build
cmake --build build -j$(nproc)  # Linux/macOS
# or
cmake --build build  # Windows
```

## Manifest Mode

TensorStore includes a `vcpkg.json` manifest file that declares all dependencies. When using vcpkg in manifest mode, dependencies are automatically installed in a local `vcpkg_installed` directory.

### Dependencies

The following core dependencies are managed through vcpkg:

- **abseil** - Abseil C++ library
- **protobuf** - Protocol Buffers
- **grpc** - gRPC framework
- **zlib** - Compression library
- **zstd** - Zstandard compression
- **brotli** - Brotli compression
- **bzip2** - bzip2 compression
- **lz4** - LZ4 compression
- **snappy** - Snappy compression
- **libjpeg-turbo** - JPEG library
- **libpng** - PNG library
- **tiff** - TIFF library
- **libwebp** - WebP library
- **curl** - URL transfer library
- **re2** - Regular expression library
- **nlohmann-json** - JSON library
- **tinyxml2** - XML parser
- **c-ares** - Async DNS resolver
- **nghttp2** - HTTP/2 library
- **openssl** - SSL/TLS library

### Optional Features

TensorStore provides optional features that can be enabled:

#### Building with Tests

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_MANIFEST_FEATURES="tests"
```

This adds:
- **gtest** - Google Test framework
- **benchmark** - Google Benchmark library

#### Building with Blosc Support

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_MANIFEST_FEATURES="blosc"
```

#### Building with AVIF Support

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_MANIFEST_FEATURES="avif"
```

#### Building with Python Bindings

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_MANIFEST_FEATURES="python"
```

#### Multiple Features

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_MANIFEST_FEATURES="tests;blosc;avif"
```

## Platform-Specific Notes

### Windows

On Windows, you may need to specify the triplet:

```bash
cmake -B build -S . ^
  -DCMAKE_TOOLCHAIN_FILE=%VCPKG_ROOT%\scripts\buildsystems\vcpkg.cmake ^
  -DVCPKG_TARGET_TRIPLET=x64-windows ^
  -DCMAKE_BUILD_TYPE=Release
```

For static linking:

```bash
-DVCPKG_TARGET_TRIPLET=x64-windows-static
```

### Linux

Standard installation works well on Linux:

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DCMAKE_BUILD_TYPE=Release
```

### macOS

On macOS, both x64 and ARM64 are supported:

```bash
# For Intel Macs
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_TARGET_TRIPLET=x64-osx \
  -DCMAKE_BUILD_TYPE=Release

# For Apple Silicon Macs
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_TARGET_TRIPLET=arm64-osx \
  -DCMAKE_BUILD_TYPE=Release
```

## Troubleshooting

### CMake doesn't find vcpkg

Ensure `CMAKE_TOOLCHAIN_FILE` is set correctly:

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake
```

Or set the `VCPKG_ROOT` environment variable, and TensorStore's CMakeLists.txt will automatically configure it.

### Dependencies fail to install

Try updating vcpkg to the latest version:

```bash
cd $VCPKG_ROOT
git pull
./bootstrap-vcpkg.sh  # or .bat on Windows
```

### Build fails with missing dependencies

Ensure you're using manifest mode and the `vcpkg.json` file is present in the TensorStore root directory.

## Using TensorStore as a vcpkg Port

To use TensorStore as a dependency in your own vcpkg-managed project, you can create a custom overlay port or wait for TensorStore to be added to the vcpkg registry.

### Creating an Overlay Port

1. Create a ports directory:

```bash
mkdir -p my-ports/tensorstore
```

2. Copy the `vcpkg.json` from TensorStore to your overlay:

```bash
cp /path/to/tensorstore/vcpkg.json my-ports/tensorstore/
```

3. Create a `portfile.cmake` in `my-ports/tensorstore/`:

```cmake
vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO google/tensorstore
    REF <commit-hash-or-tag>
    SHA512 <sha512-hash>
    HEAD_REF master
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
)

vcpkg_cmake_build()

vcpkg_cmake_install()

vcpkg_cmake_config_fixup()

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")

file(INSTALL "${SOURCE_PATH}/LICENSE" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}" RENAME copyright)
```

4. Use the overlay in your project:

```bash
vcpkg install tensorstore --overlay-ports=./my-ports
```

## Additional Resources

- [vcpkg Documentation](https://github.com/microsoft/vcpkg/tree/master/docs)
- [TensorStore Documentation](https://google.github.io/tensorstore)
- [CMake Documentation](https://cmake.org/documentation/)

## Current Limitations

- CMake build support is experimental and may not support all TensorStore features
- Some dependencies may not be available in vcpkg and might require custom ports
- The Bazel build system remains the primary and most thoroughly tested build method

## Contributing

If you encounter issues with vcpkg integration or have suggestions for improvements, please file an issue on the [TensorStore GitHub repository](https://github.com/google/tensorstore/issues).
