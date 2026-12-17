// ==== zhongguo-jumin-shenfenzheng-haoma
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    let b = s
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    let shape = !b.isEmpty
        && b[..<(b.count - 1)].allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
        && ((b[b.count - 1] >= UInt8(ascii: "0") && b[b.count - 1] <= UInt8(ascii: "9"))
            || b[b.count - 1] == UInt8(ascii: "X"))
    if !shape {
        return .characters
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if b.count != 18 {
        return .length
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if !isCalendarDate(field(s[6..<10]), field(s[10..<12]), field(s[12..<14])) {
        return .date
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    // The weighted sum modulo 11 selects the check character.
    let index = weightedSum(digitsOf(s[0..<17]), weights) % 11
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return Array("10X98765432".utf8)[index] == b[17] ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // The number has no separators to strip, so the value is used exactly as given.
    value
}
// TESTS
func testCoversWorkedCases() {
    expect("01010519491231002X", .checksum)
}

func testChecksCheckXAndLeapYears() {
    expect("11010519491231002X", nil)
    expect("110105200002290021", nil)
    expect("11010519000229002X", .date)
    expect("11010519491231002x", .characters)
    expect("110105491231002", .length)
}
