cmake_minimum_required(VERSION 3.25)
set(app_name luckfox_app)
include(cmake/project-name.cmake OPTIONAL)
project(${app_name} LANGUAGES C)

add_executable(app src/main.c)
target_compile_features(app PRIVATE c_std_11)
target_compile_options(app PRIVATE -Wall -Wextra -Wpedantic)

enable_testing()
add_test(NAME hello COMMAND "${CMAKE_COMMAND}"
    "-DAPP=$<TARGET_FILE:app>"
    "-DEMULATOR=${CMAKE_CROSSCOMPILING_EMULATOR}"
    -P "${CMAKE_CURRENT_SOURCE_DIR}/tests/hello.cmake")
