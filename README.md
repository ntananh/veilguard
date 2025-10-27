# VeilGuard

A minimal cross-platform privacy overlay daemon written in modern C++20.

## Build

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
cmake --build .
./veilguardd
```
---

## `cmake/PlatformConfig.cmake`

```cmake
# Common compiler flags and warnings
if (MSVC)
    add_compile_options(/W4 /permissive-)
else()
    add_compile_options(-Wall -Wextra -Wpedantic)
endif()
```
