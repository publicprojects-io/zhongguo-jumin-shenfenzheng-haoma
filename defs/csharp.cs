// ==== zhongguo-jumin-shenfenzheng-haoma
private static E? ValidateCompact(string s)
{
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    var shape = s.Length > 0
        && (s.Length == 1 || IsDigits(s[..^1]))
        && (s[^1] is (>= '0' and <= '9') or 'X');
    if (!shape)
    {
        return E.Characters;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.Length != 18)
    {
        return E.Length;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!IsCalendarDate(Field(s[6..10]), Field(s[10..12]), Field(s[12..14])))
    {
        return E.Date;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    int[] weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    var index = WeightedSum(DigitsOf(s[..17]), weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432"[index] == s[17] ? null : E.Checksum;
}
private static string CompactUnchecked(string value)
{
    // The number has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Checksum, Id.Validate("01010519491231002X"));
}

/// <summary>Checks check x and leap years.</summary>
[Fact]
public void ChecksCheckXAndLeapYears()
{
    Assert.Null(Id.Validate("11010519491231002X"));
    Assert.Null(Id.Validate("110105200002290021"));
    Assert.Equal(E.Date, Id.Validate("11010519000229002X"));
    Assert.Equal(E.Characters, Id.Validate("11010519491231002x"));
    Assert.Equal(E.Length, Id.Validate("110105491231002"));
}
