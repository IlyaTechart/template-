execute_process(COMMAND ${EMULATOR} "${APP}" RESULT_VARIABLE status OUTPUT_VARIABLE output)
if(NOT status STREQUAL "0" OR NOT output STREQUAL "Hello, world!\n")
    message(FATAL_ERROR "app exited with '${status}', stdout was '${output}'")
endif()
