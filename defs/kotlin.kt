// ==== zhongguo-jumin-shenfenzheng-haoma
private fun validateCompact(s: String): ErrorKind? {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    val shape = s.isNotEmpty() &&
        (0 until s.length - 1).all { s[it] in '0'..'9' } &&
        (s[s.length - 1] in '0'..'9' || s[s.length - 1] == 'X')
    if (!shape) {
        return ErrorKind.CHARACTERS
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.length != 18) {
        return ErrorKind.LENGTH
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s.substring(6, 10)), field(s.substring(10, 12)), field(s.substring(12, 14)))) {
        return ErrorKind.DATE
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    val weights = intArrayOf(7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2)
    // The weighted sum modulo 11 selects the check character.
    val index = weightedSum(digitsOf(s.substring(0, 17)), weights) % 11
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return if ("10X98765432"[index] == s[17]) null else ErrorKind.CHECKSUM
}

private fun compactUnchecked(value: String): String {
    // The number has no separators to strip, so the value is used exactly as given.
    return value
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("01010519491231002X", ErrorKind.CHECKSUM)
}

@Test
fun checksCheckXAndLeapYears() {
    expect("11010519491231002X", null)
    expect("110105200002290021", null)
    expect("11010519000229002X", ErrorKind.DATE)
    expect("11010519491231002x", ErrorKind.CHARACTERS)
    expect("110105491231002", ErrorKind.LENGTH)
}
