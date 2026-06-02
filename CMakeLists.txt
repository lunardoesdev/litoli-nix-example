# Require a recent version of CMake
cmake_minimum_required(VERSION 3.14)

# Set your project's name and version
project(MyRaylibProject VERSION 1.0.0 LANGUAGES C CXX)


set(CPM_SOURCE_CACHE .cache/CPM)
include(cmake/CPM.cmake)


CPMAddPackage("gh:raysan5/raylib#6.0")

# --- Add your executable and link it ---
add_executable(${PROJECT_NAME} demo.c)
target_link_libraries(${PROJECT_NAME} PRIVATE raylib)

# Optional: Set the C++ standard (raylib works with C++11 and up)
set_target_properties(${PROJECT_NAME} PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
)
