// A second translation unit that includes the header. The test program links it with
// test_zhongguo_jumin_shenfenzheng_haoma.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/zhongguo_jumin_shenfenzheng_haoma.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::zhongguo_jumin_shenfenzheng_haoma::is_valid(value);
}
