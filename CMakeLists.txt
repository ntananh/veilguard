cmake_minimum_required(VERSION 3.21)
project(veilguard LANGUAGES C CXX)

# --- Compiler setup ---
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# --- Main executable ---
add_executable(veilguardd
    src/core/veilguardd.cpp
    src/core/config.cpp
    src/core/utils.cpp
)

target_include_directories(veilguardd PRIVATE include)

# --- Platform-specific sources & libraries ---
if(APPLE)
    enable_language(OBJCXX)
    target_sources(veilguardd PRIVATE 
        src/macos/overlay.mm
        src/macos/app_delegate.mm
    )
    target_link_libraries(veilguardd PRIVATE "-framework Cocoa" "-framework AppKit")
elseif(WIN32)
    target_sources(veilguardd PRIVATE src/windows/overlay.cpp)
    target_link_libraries(veilguardd PRIVATE Dwmapi User32)
else()
    target_sources(veilguardd PRIVATE src/linux/overlay.cpp)
    find_package(X11 REQUIRED)
    target_link_libraries(veilguardd PRIVATE X11)
endif()

# --- Optional warnings & flags ---
if (MSVC)
    target_compile_options(veilguardd PRIVATE /W4 /permissive-)
else()
    target_compile_options(veilguardd PRIVATE -Wall -Wextra -Wpedantic)
endif()
