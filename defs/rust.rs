// ==== zhongguo-jumin-shenfenzheng-haoma
// COMPACT: none; the value is taken exactly as given
// EXAMPLE: "11010519491231002X"
/// Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
/// check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
/// 10X98765432 (ISO 7064 MOD 11-2).
fn validate_compact(s: &str) -> Result<(), E> {
    let b = s.as_bytes();
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    let shape = !b.is_empty()
        && b[..b.len() - 1].iter().all(u8::is_ascii_digit)
        && (b[b.len() - 1].is_ascii_digit() || b[b.len() - 1] == b'X');
    if !shape {
        return Err(E::Characters);
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if b.len() != 18 {
        return Err(E::Length);
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if !is_calendar_date(field(&s[6..10]), field(&s[10..12]), field(&s[12..14])) {
        return Err(E::Date);
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    let index = weighted_sum(&digits_of(&s[..17]), &weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    if b"10X98765432"[usize::try_from(index).unwrap_or(0)] == b[17] { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // The number has no separators to strip, so the value is used exactly as given.
    value.to_string()
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("01010519491231002X"), Err(E::Checksum));
}

#[test]
fn checks_check_x_and_leap_years() {
    assert_eq!(validate("11010519491231002X"), Ok(()));
    assert_eq!(validate("110105200002290021"), Ok(()));
    assert_eq!(validate("11010519000229002X"), Err(E::Date));
    assert_eq!(validate("11010519491231002x"), Err(E::Characters));
    assert_eq!(validate("110105491231002"), Err(E::Length));
}
