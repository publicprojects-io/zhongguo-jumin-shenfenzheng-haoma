// Package zhongguo_jumin_shenfenzheng_haoma validates the Resident Identity Card Number of China
// (居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ)).
//
// Eighteen characters under national standard GB 11643. The first six digits encode the region of
// registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
// number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is
// a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
// digits — a value of 10 is written as the letter X.
//
// Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
// check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
// 10X98765432 (ISO 7064 MOD 11-2).
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Date: the embedded date of birth is not a real calendar date.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate zhongguo-jumin-shenfenzheng-haoma: same rules, same
// error kinds, same worked examples. The contract is in spec/index.md.
package zhongguo_jumin_shenfenzheng_haoma

// ErrorKind is why an identifier failed validation: which rule it broke. It implements error,
// and its message never contains any part of the input, so it is safe to log. The kinds are the
// same in every identifier module of this family, and match the Rust crates' Error variants.
type ErrorKind int

// none is the internal "no rule broken" result of the validator; Validate turns it into nil.
const none ErrorKind = -1

const (
	// Characters: Characters that cannot appear in this identifier. For this identifier: a character
	// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
	// letter, or a symbol.
	Characters ErrorKind = iota

	// Length: The wrong number of characters. For this identifier: too few or too many characters once
	// separators are removed.
	Length

	// Checksum: The check digit or check letter does not match. For this identifier: the check digit
	// or check letter does not match the rest of the number, which usually means a typing mistake.
	Checksum

	// Date: An embedded date of birth that is not a real calendar date. For this identifier: the
	// embedded date of birth is not a real calendar date.
	Date

	// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
	// impossible serial). Never reported by this identifier; it exists so that every identifier
	// package has the same error kinds.
	Structure
)

// Error returns a short lower-case description of the rule, the same text as the Rust crate's
// Display. It never contains any part of the input.
func (k ErrorKind) Error() string {
	switch k {
	case Characters:
		return "characters that cannot appear in this identifier"
	case Length:
		return "the wrong number of characters"
	case Checksum:
		return "the check digit or check letter does not match"
	case Date:
		return "an embedded date that is not a real calendar date"
	case Structure:
		return "a structural rule of the scheme is broken"
	}
	return "unknown error kind"
}

// String returns the kind's name, such as "Checksum".
func (k ErrorKind) String() string {
	switch k {
	case Characters:
		return "Characters"
	case Length:
		return "Length"
	case Checksum:
		return "Checksum"
	case Date:
		return "Date"
	case Structure:
		return "Structure"
	}
	return "ErrorKind(?)"
}

// Validate validates a Resident Identity Card Number (China). The value is first reduced to its
// Compact form; the rules then run in order and the first one broken is returned as an ErrorKind.
// It returns nil when every rule passes. A passing value is well formed; it is not proof that the
// identifier was issued.
func Validate(value string) error {
	// Separators are removed first, then the identifier's own rules run on what remains.
	if k := validateCompact(compactUnchecked(value)); k != none {
		return k
	}
	return nil
}

// IsValid reports whether Validate accepts the identifier.
func IsValid(value string) bool {
	return Validate(value) == nil
}

// Compact returns the form that is validated and stored. The identifier as the validator reads it:
// separators removed (none; the value is taken exactly as given); nothing else is touched. It never
// fails: validation, not normalization, decides whether a value is acceptable. Applying it twice
// gives the same result as applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// ZhongguoJuminShenfenzhengHaoma is a Resident Identity Card Number (China) that has passed
// Validate, held in its Compact form. Make one with Parse; two spellings of one identifier give
// equal values. The zero value holds an empty string and was never validated.
type ZhongguoJuminShenfenzhengHaoma struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (ZhongguoJuminShenfenzhengHaoma, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return ZhongguoJuminShenfenzhengHaoma{}, k
	}
	return ZhongguoJuminShenfenzhengHaoma{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id ZhongguoJuminShenfenzhengHaoma) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id ZhongguoJuminShenfenzhengHaoma) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *ZhongguoJuminShenfenzhengHaoma) UnmarshalText(text []byte) error {
	parsed, err := Parse(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or none when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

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

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

// digitsOf returns the value of each byte of an all-digit string.
func digitsOf(s string) []int {
	digits := make([]int, len(s))
	for i := 0; i < len(s); i++ {
		digits[i] = int(s[i]) - '0'
	}
	return digits
}

// number returns the decimal value of an all-digit string; a value too large saturates at MaxUint64.
func number(s string) uint64 {
	const maxUint64 = ^uint64(0)
	var n uint64
	for i := 0; i < len(s); i++ {
		d := uint64(s[i] - '0')
		if n > (maxUint64-d)/10 {
			n = maxUint64
		} else {
			n = n*10 + d
		}
	}
	return n
}

// field returns the decimal value of a short all-digit field (a day, a month, a year); saturates at MaxInt32.
func field(s string) int {
	const maxInt32 = 1<<31 - 1
	n := number(s)
	if n > maxInt32 {
		return maxInt32
	}
	return int(n)
}

// weightedSum returns the sum of each digit times its weight, over as many digits as both
// slices have.
func weightedSum(digits []int, weights []int) int {
	sum := 0
	for i := 0; i < len(digits) && i < len(weights); i++ {
		sum += digits[i] * weights[i]
	}
	return sum
}

// isCalendarDate reports whether year, month (1 to 12) and day name a real calendar day; the
// year is a full year.
func isCalendarDate(year, month, day int) bool {
	leap := (year%4 == 0 && year%100 != 0) || year%400 == 0
	last := 0
	switch month {
	case 1, 3, 5, 7, 8, 10, 12:
		last = 31
	case 4, 6, 9, 11:
		last = 30
	case 2:
		if leap {
			last = 29
		} else {
			last = 28
		}
	}
	return day >= 1 && day <= last
}
