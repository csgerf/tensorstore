# vcpkg Integration Files

This directory contains example files and documentation for integrating TensorStore with vcpkg.

## Files

### portfile.cmake.example

This is an example portfile that demonstrates how to create a vcpkg port for TensorStore. This would typically be used by:

1. vcpkg registry maintainers who want to add TensorStore to the official vcpkg registry
2. Users who want to create a custom overlay port for TensorStore in their own projects

**Usage:**

To create a local vcpkg port:

```bash
# 1. Create an overlay ports directory
mkdir -p my-vcpkg-ports/tensorstore

# 2. Copy the example portfile
cp portfile.cmake.example my-vcpkg-ports/tensorstore/portfile.cmake

# 3. Copy the vcpkg.json from TensorStore root
cp ../../vcpkg.json my-vcpkg-ports/tensorstore/

# 4. Install using the overlay
vcpkg install tensorstore --overlay-ports=./my-vcpkg-ports
```

## Root Directory Files

The following vcpkg-related files are located in the TensorStore root directory:

### vcpkg.json

The main manifest file that declares:
- TensorStore package metadata (name, version, description)
- All required dependencies
- Optional features (tests, blosc, avif, python)
- Dependency version constraints

This file serves two purposes:
1. When building TensorStore with vcpkg (manifest mode)
2. As a template for creating a vcpkg port

### vcpkg-configuration.json

Configuration file for vcpkg that specifies:
- Default registry settings
- Custom registry overlays (if needed)
- vcpkg baseline version

### VCPKG.md

Comprehensive documentation for building TensorStore with vcpkg, including:
- Prerequisites and setup instructions
- Quick start guide
- Platform-specific instructions (Windows, Linux, macOS)
- Feature flags and options
- Troubleshooting tips

## Creating a vcpkg Port

To submit TensorStore to the official vcpkg registry:

1. Fork the [vcpkg repository](https://github.com/microsoft/vcpkg)
2. Create a new port directory: `ports/tensorstore/`
3. Add the required files:
   - `portfile.cmake` (based on the example)
   - `vcpkg.json` (from TensorStore root)
4. Test the port:
   ```bash
   vcpkg install tensorstore --overlay-ports=./ports
   ```
5. Submit a pull request to vcpkg repository

## Dependencies

TensorStore has many dependencies. The vcpkg.json file maps these from the Bazel build system to their vcpkg equivalents:

| Bazel Dependency | vcpkg Port | Notes |
|-----------------|------------|-------|
| abseil-cpp | abseil | Core utilities |
| protobuf | protobuf | Serialization |
| grpc | grpc | RPC framework |
| zlib | zlib | Compression |
| zstd | zstd | Compression |
| brotli | brotli | Compression |
| re2 | re2 | Regex engine |
| nlohmann_json | nlohmann-json | JSON parsing |
| googletest | gtest | Testing (optional) |
| benchmark | benchmark | Benchmarking (optional) |

Some dependencies may need special handling or may not be available in vcpkg.

## CMake Integration

The TensorStore CMakeLists.txt has been enhanced to detect and work with vcpkg:

```cmake
# Automatic vcpkg detection via VCPKG_ROOT environment variable
if(DEFINED ENV{VCPKG_ROOT} AND NOT DEFINED CMAKE_TOOLCHAIN_FILE)
  set(CMAKE_TOOLCHAIN_FILE "$ENV{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake"
      CACHE STRING "")
endif()

# vcpkg detection and status message
if(DEFINED CMAKE_TOOLCHAIN_FILE AND CMAKE_TOOLCHAIN_FILE MATCHES "vcpkg.cmake")
  message(STATUS "TensorStore: Building with vcpkg")
  set(TENSORSTORE_USE_VCPKG ON)
endif()
```

## Additional Resources

- [vcpkg Documentation](https://github.com/microsoft/vcpkg/tree/master/docs)
- [Creating vcpkg Ports](https://github.com/microsoft/vcpkg/blob/master/docs/examples/packaging-github-repos.md)
- [vcpkg Manifest Mode](https://github.com/microsoft/vcpkg/blob/master/docs/users/manifests.md)
- [TensorStore Build Documentation](https://google.github.io/tensorstore)
