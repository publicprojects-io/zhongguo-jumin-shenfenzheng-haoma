# ==== zhongguo-jumin-shenfenzheng-haoma
def validate_compact(s)
  # Character set: all digits, except that the last character (the check) may be X, which
  # stands for the value 10. Lower-case x or any other character is Characters. (A non-ASCII
  # character fails here, so from now on s.length is the Rust byte length.)
  return :characters unless s.match?(/\A[0-9]*[0-9X]\z/)
  # Only the current 18-character form is accepted (the old 15-digit form is not); else
  # Length.
  return :length unless s.length == 18
  # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
  # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
  # exactly; a date that does not exist is Date.
  return :date unless is_calendar_date(field(s[6...10]), field(s[10...12]), field(s[12...14]))

  # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
  # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
  weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
  # The weighted sum modulo 11 selects the check character.
  index = weighted_sum(digits_of(s[0...17]), weights) % 11
  # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
  # down to 2. The selected character must equal the 18th, else Checksum.
  "10X98765432"[index] == s[17] ? nil : :checksum
end

# The value exactly as given.
#
# @param value [String]
# @return [String]
def compact_unchecked(value)
  # The number has no separators to strip, so the value is used exactly as given.
  value
end
# TESTS
def test_covers_worked_cases
  assert_kind "01010519491231002X", :checksum
end

def test_checks_check_x_and_leap_years
  assert_kind "11010519491231002X", nil
  assert_kind "110105200002290021", nil
  assert_kind "11010519000229002X", :date
  assert_kind "11010519491231002x", :characters
  assert_kind "110105491231002", :length
end
