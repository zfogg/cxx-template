include(FetchContent)
set(CXX_TEMPLATE_CATCH2_REVISION 2b60af89e23d28eefc081bc930831ee9d45ea58b)
option(CXX_TEMPLATE_OFFLINE "Disallow fetching dependencies" OFF)
set(FETCHCONTENT_FULLY_DISCONNECTED ${CXX_TEMPLATE_OFFLINE})
set(catch_source
    "${DEPENDENCY_CACHE_SRC_DIR}/catch2/${CXX_TEMPLATE_CATCH2_REVISION}")
string(
  SHA256 build_key
  "${CMAKE_BINARY_DIR};${CMAKE_CXX_COMPILER};${CMAKE_CXX_COMPILER_VERSION};${CMAKE_CXX_FLAGS};${CMAKE_BUILD_TYPE};${CMAKE_SYSTEM_PROCESSOR};${CXX_TEMPLATE_CATCH2_REVISION}"
)
set(catch_build "${DEPENDENCY_CACHE_BUILD_DIR}/catch2/${build_key}")
file(MAKE_DIRECTORY "${DEPENDENCY_CACHE_SRC_DIR}/catch2")
file(LOCK "${DEPENDENCY_CACHE_SRC_DIR}/catch2/populate.lock" GUARD FILE TIMEOUT
     300)
fetchcontent_declare(
  Catch2
  GIT_REPOSITORY https://github.com/catchorg/Catch2.git
  GIT_TAG ${CXX_TEMPLATE_CATCH2_REVISION}
  SOURCE_DIR "${catch_source}"
  BINARY_DIR "${catch_build}")
fetchcontent_makeavailable(Catch2)
list(APPEND CMAKE_MODULE_PATH "${catch_source}/extras")
include(Catch)
add_executable(cxx-template-catch tests/unit/prime_tests.cpp)
target_compile_features(cxx-template-catch PRIVATE cxx_std_23)
target_link_libraries(
  cxx-template-catch
  PRIVATE ${default_library} Catch2::Catch2WithMain)
catch_discover_tests(cxx-template-catch)
