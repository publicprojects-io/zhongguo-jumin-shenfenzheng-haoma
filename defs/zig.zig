// ==== zhongguo-jumin-shenfenzheng-haoma
/// The longest compact form a valid value can have.
const max_compact_length: usize = 18;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    var shape = s.len != 0;
    if (shape) {
        for (s[0 .. s.len - 1]) |c| {
            if (!isAsciiDigit(c)) shape = false;
        }
        const last = s[s.len - 1];
        if (!isAsciiDigit(last) and last != 'X') shape = false;
    }
    if (!shape) return .characters;
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.len != 18) return .length;
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s[6..10]), field(s[10..12]), field(s[12..14]))) return .date;
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    const weights = [_]i64{ 7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2 };
    // The weighted sum modulo 11 selects the check character.
    var buf: [17]i64 = undefined;
    const index = @mod(weightedSum(digitsOf(s[0..17], &buf), &weights), 11);
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    if ("10X98765432"[@intCast(index)] == s[17]) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // The number has no separators to strip, so the value is used exactly as given.
    @memcpy(out[0..value.len], value);
    return out[0..value.len];
}
// TESTS
test "covers_worked_cases" {
    try expect("01010519491231002X", .checksum);
}

test "checks_check_x_and_leap_years" {
    try expect("11010519491231002X", null);
    try expect("110105200002290021", null);
    try expect("11010519000229002X", .date);
    try expect("11010519491231002x", .characters);
    try expect("110105491231002", .length);
}
