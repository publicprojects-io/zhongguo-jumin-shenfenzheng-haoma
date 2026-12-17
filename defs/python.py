# ==== zhongguo-jumin-shenfenzheng-haoma
def _validate_compact(s: str) -> ErrorKind | None:
    # Character set: all digits, except that the last character (the check) may be X, which
    # stands for the value 10. Lower-case x or any other character is Characters. (A non-ASCII
    # character fails here, so from now on len(s) is the Rust byte length.)
    shape = (
        s != ""
        and all("0" <= c <= "9" for c in s[:-1])
        and ("0" <= s[-1] <= "9" or s[-1] == "X")
    )
    if not shape:
        return ErrorKind.CHARACTERS
    # Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if len(s) != 18:
        return ErrorKind.LENGTH
    # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    # exactly; a date that does not exist is Date.
    if not _is_calendar_date(_field(s[6:10]), _field(s[10:12]), _field(s[12:14])):
        return ErrorKind.DATE
    # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    # The weighted sum modulo 11 selects the check character.
    index = _weighted_sum(_digits_of(s[:17]), weights) % 11
    # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    # down to 2. The selected character must equal the 18th, else Checksum.
    return None if "10X98765432"[index] == s[17] else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # The number has no separators to strip, so the value is used exactly as given.
    return value
# TESTS
def test_covers_worked_cases() -> None:
    expect("01010519491231002X", ErrorKind.CHECKSUM)


def test_checks_check_x_and_leap_years() -> None:
    expect("11010519491231002X", None)
    expect("110105200002290021", None)
    expect("11010519000229002X", ErrorKind.DATE)
    expect("11010519491231002x", ErrorKind.CHARACTERS)
    expect("110105491231002", ErrorKind.LENGTH)
