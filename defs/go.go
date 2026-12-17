// ==== zhongguo-jumin-shenfenzheng-haoma
func validateCompact(s string) ErrorKind {
	// Character set: all digits, except that the last character (the check) may be X, which
	// stands for the value 10. Lower-case x or any other character is Characters.
	shape := len(s) > 0
	if shape {
		for i := 0; i < len(s)-1; i++ {
			if s[i] < '0' || s[i] > '9' {
				shape = false
			}
		}
		last := s[len(s)-1]
		if !((last >= '0' && last <= '9') || last == 'X') {
			shape = false
		}
	}
	if !shape {
		return Characters
	}
	// Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
	if len(s) != 18 {
		return Length
	}
	// Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
	// full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
	// exactly; a date that does not exist is Date.
	if !isCalendarDate(field(s[6:10]), field(s[10:12]), field(s[12:14])) {
		return Date
	}
	// Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
	// MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
	weights := []int{7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}
	// The weighted sum modulo 11 selects the check character.
	index := weightedSum(digitsOf(s[:17]), weights) % 11
	// Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
	// down to 2. The selected character must equal the 18th, else Checksum.
	if "10X98765432"[index] == s[17] {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// The number has no separators to strip, so the value is used exactly as given.
	return value
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "01010519491231002X", Checksum)
}

func TestChecksCheckXAndLeapYears(t *testing.T) {
	expect(t, "11010519491231002X", none)
	expect(t, "110105200002290021", none)
	expect(t, "11010519000229002X", Date)
	expect(t, "11010519491231002x", Characters)
	expect(t, "110105491231002", Length)
}
