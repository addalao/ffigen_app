# The Flutter tooling requires that developers have CMake 3.10 or later
# installed. You should not increase this version, as doing so will cause
# the plugin to fail to compile for some customers of the plugin.
cmake_minimum_required(VERSION 3.10)

project(ffigen_app_library VERSION 0.0.1 LANGUAGES C CXX)

find_library(
    log-lib
    log
)

add_library(ffigen_app SHARED
  "ffigen_app.c"
  "./my_d/test.cpp"
)

set_target_properties(ffigen_app PROPERTIES
  PUBLIC_HEADER ffigen_app.h
  OUTPUT_NAME "ffigen_app"
)

target_compile_definitions(ffigen_app PUBLIC DART_SHARED_LIB)

target_link_libraries(ffigen_app  ${log-lib} c++_shared)

if (ANDROID)
  # Support Android 15 16k page size
  target_link_options(ffigen_app PRIVATE "-Wl,-z,max-page-size=16384")
endif()
