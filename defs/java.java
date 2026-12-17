// ==== zhongguo-jumin-shenfenzheng-haoma
private static ErrorKind validateCompact(String s) {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    boolean shape = !s.isEmpty();
    for (int i = 0; shape && i < s.length() - 1; i++) {
        char c = s.charAt(i);
        shape = c >= '0' && c <= '9';
    }
    if (shape) {
        char c = s.charAt(s.length() - 1);
        shape = (c >= '0' && c <= '9') || c == 'X';
    }
    if (!shape) {
        return ErrorKind.CHARACTERS;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.length() != 18) {
        return ErrorKind.LENGTH;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s.substring(6, 10)), field(s.substring(10, 12)), field(s.substring(12, 14)))) {
        return ErrorKind.DATE;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    int[] weights = {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2};
    // The weighted sum modulo 11 selects the check character.
    int index = weightedSum(digitsOf(s.substring(0, 17)), weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432".charAt(index) == s.charAt(17) ? null : ErrorKind.CHECKSUM;
}
private static String compactUnchecked(String value) {
    // The number has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("01010519491231002X", ErrorKind.CHECKSUM);
}

@Test
void checksCheckXAndLeapYears() {
    expect("11010519491231002X", null);
    expect("110105200002290021", null);
    expect("11010519000229002X", ErrorKind.DATE);
    expect("11010519491231002x", ErrorKind.CHARACTERS);
    expect("110105491231002", ErrorKind.LENGTH);
}
