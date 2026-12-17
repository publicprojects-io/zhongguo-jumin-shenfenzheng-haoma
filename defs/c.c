// ==== zhongguo-jumin-shenfenzheng-haoma
static E validate_compact(const char *s, size_t n) {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    bool shape = n > 0;
    for (size_t i = 0; shape && i + 1 < n; i++) {
        shape = is_digit(s[i]);
    }
    shape = shape && (is_digit(s[n - 1]) || s[n - 1] == 'X');
    if (!shape) {
        return E_CHARACTERS;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (n != 18) {
        return E_LENGTH;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!is_calendar_date(field(s + 6, 4), field(s + 10, 2), field(s + 12, 2))) {
        return E_DATE;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    static const uint32_t weights[17] = {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2};
    // The weighted sum modulo 11 selects the check character.
    uint32_t d[17];
    digits_of(s, 17, d);
    uint32_t index = weighted_sum(d, 17, weights, 17) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432"[index] == s[17] ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // The number has no separators to strip, so the value is used exactly as given.
    for (size_t i = 0; i < length; i++) {
        emit(out, out_size, i, value[i]);
    }
    return length;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("01010519491231002X", E_CHECKSUM);
}

static void test_checks_check_x_and_leap_years(void) {
    expect("11010519491231002X", E_OK);
    expect("110105200002290021", E_OK);
    expect("11010519000229002X", E_DATE);
    expect("11010519491231002x", E_CHARACTERS);
    expect("110105491231002", E_LENGTH);
}
