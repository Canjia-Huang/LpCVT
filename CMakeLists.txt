cmake_minimum_required(VERSION 3.30)
project(LpCVT LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")

if(NOT TARGET Geolio::geolio)
    set(GEOLIO_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../geolio" CACHE PATH "Geolio source tree")
    add_subdirectory(cmake/geolio)
endif()

add_executable(LpCVT src/main.cpp)
if(MSVC)
    target_compile_options(LpCVT PRIVATE /utf-8)
endif()
target_link_libraries(LpCVT PRIVATE Geolio::geolio)

include(CTest)
if(BUILD_TESTING)
    add_test(NAME help COMMAND LpCVT --help)
    add_test(NAME invalid_exponent COMMAND LpCVT --in-mesh "${CMAKE_CURRENT_SOURCE_DIR}/data/three_holes.obj" -p 3)
    set_tests_properties(invalid_exponent PROPERTIES WILL_FAIL TRUE)
    foreach(mode IN ITEMS surface volume)
        add_test(NAME ${mode} COMMAND "${CMAKE_COMMAND}"
            "-DCLI=$<TARGET_FILE:LpCVT>" "-DMODE=${mode}"
            -P "${CMAKE_CURRENT_SOURCE_DIR}/tests/smoke.cmake")
    endforeach()
endif()
