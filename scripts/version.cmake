get_filename_component(root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
file(READ "${root}/VERSION" semantic)
string(STRIP "${semantic}" semantic)
execute_process(
  COMMAND git describe --tags --always --dirty
  WORKING_DIRECTORY "${root}"
  RESULT_VARIABLE result
  OUTPUT_VARIABLE description ERROR_QUIET OUTPUT_STRIP_TRAILING_WHITESPACE)
if(NOT result STREQUAL "0")
  set(description source-archive)
endif()
execute_process(
  COMMAND "${CMAKE_COMMAND}" -E echo "${semantic} (${description})")
