// ==== zhongguo-jumin-shenfenzheng-haoma
private static function validateCompact(string $s): ?ErrorKind
{
    $n = strlen($s);
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    $shape = $n > 0
        && ($n === 1 || self::isDigits(substr($s, 0, $n - 1)))
        && (self::isDigits($s[$n - 1]) || $s[$n - 1] === 'X');
    if (!$shape) {
        return ErrorKind::Characters;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if ($n !== 18) {
        return ErrorKind::Length;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!self::isCalendarDate(self::field(substr($s, 6, 4)), self::field(substr($s, 10, 2)), self::field(substr($s, 12, 2)))) {
        return ErrorKind::Date;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    $weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    $index = self::weightedSum(self::digitsOf(substr($s, 0, 17)), $weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return '10X98765432'[$index] === $s[17] ? null : ErrorKind::Checksum;
}

private static function compactUnchecked(string $value): string
{
    // The number has no separators to strip, so the value is used exactly as given.
    return $value;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('01010519491231002X', ErrorKind::Checksum);
}

public function testChecksCheckXAndLeapYears(): void
{
    $this->expect('11010519491231002X', null);
    $this->expect('110105200002290021', null);
    $this->expect('11010519000229002X', ErrorKind::Date);
    $this->expect('11010519491231002x', ErrorKind::Characters);
    $this->expect('110105491231002', ErrorKind::Length);
}
