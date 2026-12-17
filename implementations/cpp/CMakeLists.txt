cmake_minimum_required(VERSION 3.16)

project(zhongguo_jumin_shenfenzheng_haoma
  VERSION 0.1.0
  DESCRIPTION "Validate the Resident Identity Card Number of China"
  HOMEPAGE_URL "https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::zhongguo_jumin_shenfenzheng_haoma to get the include path and C++17.
add_library(zhongguo_jumin_shenfenzheng_haoma INTERFACE)
add_library(publicprojects::zhongguo_jumin_shenfenzheng_haoma ALIAS zhongguo_jumin_shenfenzheng_haoma)
target_include_directories(zhongguo_jumin_shenfenzheng_haoma INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(zhongguo_jumin_shenfenzheng_haoma INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(zhongguo_jumin_shenfenzheng_haoma CONFIG REQUIRED) provides publicprojects::zhongguo_jumin_shenfenzheng_haoma.
install(TARGETS zhongguo_jumin_shenfenzheng_haoma EXPORT zhongguo_jumin_shenfenzheng_haoma-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT zhongguo_jumin_shenfenzheng_haoma-targets
  FILE zhongguo_jumin_shenfenzheng_haomaConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/zhongguo_jumin_shenfenzheng_haoma)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_zhongguo_jumin_shenfenzheng_haoma tests/test_zhongguo_jumin_shenfenzheng_haoma.cpp tests/second_unit.cpp)
    target_link_libraries(test_zhongguo_jumin_shenfenzheng_haoma PRIVATE publicprojects::zhongguo_jumin_shenfenzheng_haoma)
    set_target_properties(test_zhongguo_jumin_shenfenzheng_haoma PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_zhongguo_jumin_shenfenzheng_haoma PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_zhongguo_jumin_shenfenzheng_haoma PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_zhongguo_jumin_shenfenzheng_haoma COMMAND test_zhongguo_jumin_shenfenzheng_haoma)
  endif()
endif()
