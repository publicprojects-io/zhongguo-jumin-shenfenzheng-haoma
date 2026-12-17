// ==== zhongguo-jumin-shenfenzheng-haoma
function validateCompact(s: string): ErrorKind | null {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    const last = s.slice(-1);
    const shape = s.length > 0 && /^[0-9]*$/.test(s.slice(0, -1)) && /^[0-9X]$/.test(last);
    if (!shape) return "Characters";
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.length !== 18) return "Length";
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s.slice(6, 10)), field(s.slice(10, 12)), field(s.slice(12, 14)))) {
        return "Date";
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    const weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    const index = weightedSum(digitsOf(s.slice(0, 17)), weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432".charAt(index) === last ? null : "Checksum";
}
function compact(value: string): string {
    // The number has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
test("covers worked cases", () => {
    expect(validate("01010519491231002X")).toEqual({ valid: false, error: "Checksum" });
});

test("checks check x and leap years", () => {
    expect(validate("11010519491231002X")).toEqual({ valid: true });
    expect(validate("110105200002290021")).toEqual({ valid: true });
    expect(validate("11010519000229002X")).toEqual({ valid: false, error: "Date" });
    expect(validate("11010519491231002x")).toEqual({ valid: false, error: "Characters" });
    expect(validate("110105491231002")).toEqual({ valid: false, error: "Length" });
});
