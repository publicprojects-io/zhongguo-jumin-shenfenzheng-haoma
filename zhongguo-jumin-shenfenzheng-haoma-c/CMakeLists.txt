# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(zhongguo_jumin_shenfenzheng_haoma LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(zhongguo_jumin_shenfenzheng_haoma STATIC src/zhongguo_jumin_shenfenzheng_haoma.c)
target_include_directories(zhongguo_jumin_shenfenzheng_haoma PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(zhongguo_jumin_shenfenzheng_haoma PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_zhongguo_jumin_shenfenzheng_haoma tests/test_zhongguo_jumin_shenfenzheng_haoma.c)
  target_link_libraries(test_zhongguo_jumin_shenfenzheng_haoma PRIVATE zhongguo_jumin_shenfenzheng_haoma)
  if(NOT MSVC)
    target_compile_options(test_zhongguo_jumin_shenfenzheng_haoma PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_zhongguo_jumin_shenfenzheng_haoma COMMAND test_zhongguo_jumin_shenfenzheng_haoma)
endif()
