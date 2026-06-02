# Require a recent version of CMake
cmake_minimum_required(VERSION 3.14)

# Set your project's name and version
project(MyRaylibProject VERSION 1.0.0 LANGUAGES C CXX)

# Use the litoli Debian SDK as sysroot when LITOLI_SDK env var is set
if(DEFINED ENV{LITOLI_SDK})
  set(CMAKE_SYSROOT "$ENV{LITOLI_SDK}")
  set(CMAKE_LIBRARY_ARCHITECTURE "x86_64-linux-gnu")
  set(CMAKE_LIBRARY_PATH "$ENV{LITOLI_SDK}/usr/lib/x86_64-linux-gnu")
  set(CMAKE_INCLUDE_PATH "$ENV{LITOLI_SDK}/usr/include")
  add_compile_options(-D_GNU_SOURCE)
  add_link_options("-Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2")
  message(STATUS "Using litoli SDK sysroot: ${CMAKE_SYSROOT}")
endif()

# download CPM.cmake
file(
  DOWNLOAD
  https://github.com/cpm-cmake/CPM.cmake/releases/download/v0.40.8/CPM.cmake
  ${CMAKE_CURRENT_BINARY_DIR}/cmake/CPM.cmake
  EXPECTED_HASH SHA256=78ba32abdf798bc616bab7c73aac32a17bbd7b06ad9e26a6add69de8f3ae4791
)
include(${CMAKE_CURRENT_BINARY_DIR}/cmake/CPM.cmake)

# Dependencies
set(RAYLIB_VERSION 6.0)
find_package(raylib ${RAYLIB_VERSION} QUIET) # QUIET or REQUIRED
if (NOT raylib_FOUND) # If there's none, fetch and build raylib
  include(FetchContent)
  FetchContent_Declare(
    raylib
    DOWNLOAD_EXTRACT_TIMESTAMP OFF
    URL https://github.com/raysan5/raylib/archive/refs/tags/${RAYLIB_VERSION}.tar.gz
  )
  FetchContent_GetProperties(raylib)
  if (NOT raylib_POPULATED) # Have we downloaded raylib yet?
    set(FETCHCONTENT_QUIET NO)
    FetchContent_MakeAvailable(raylib)
  endif()
endif()


# --- Add your executable and link it ---
add_executable(${PROJECT_NAME} demo.c)
target_link_libraries(${PROJECT_NAME} PRIVATE raylib)

# Optional: Set the C++ standard (raylib works with C++11 and up)
set_target_properties(${PROJECT_NAME} PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
)