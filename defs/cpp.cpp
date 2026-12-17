// ==== zhongguo-jumin-shenfenzheng-haoma
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    bool shape = !s.empty();
    if (shape) {
        for (std::size_t i = 0; i + 1 < s.size(); ++i) {
            if (!is_ascii_digit(s[i])) {
                shape = false;
            }
        }
        const char last = s[s.size() - 1];
        if (!is_ascii_digit(last) && last != 'X') {
            shape = false;
        }
    }
    if (!shape) {
        return error_kind::characters;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.size() != 18) {
        return error_kind::length;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!is_calendar_date(field(s.substr(6, 4)), field(s.substr(10, 2)), field(s.substr(12, 2)))) {
        return error_kind::date;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    // The weighted sum modulo 11 selects the check character.
    const long long index =
        weighted_sum(digits_of(s.substr(0, 17)), {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    if (std::string_view("10X98765432")[static_cast<std::size_t>(index)] == s[17]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}

inline std::string compact_unchecked(std::string_view value) {
    // The number has no separators to strip, so the value is used exactly as given.
    return std::string(value);
}
// TESTS
void test_covers_worked_cases() {
    expect("01010519491231002X", error_kind::checksum);
}

void test_checks_check_x_and_leap_years() {
    expect("11010519491231002X", std::nullopt);
    expect("110105200002290021", std::nullopt);
    expect("11010519000229002X", error_kind::date);
    expect("11010519491231002x", error_kind::characters);
    expect("110105491231002", error_kind::length);
}
