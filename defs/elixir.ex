# ==== zhongguo-jumin-shenfenzheng-haoma
defp validate_compact(s) do
  n = byte_size(s)
  # Character set: all digits, except that the last character (the check) may be X, which
  # stands for the value 10. Lower-case x or any other character is Characters.
  shape =
    n > 0 and
      Enum.all?(:binary.bin_to_list(binary_part(s, 0, n - 1)), &(&1 in ?0..?9)) and
      (:binary.at(s, n - 1) in ?0..?9 or :binary.at(s, n - 1) == ?X)

  cond do
    not shape ->
      {:error, :characters}

    # Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    n != 18 ->
      {:error, :length}

    # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    # exactly; a date that does not exist is Date.
    not is_calendar_date(
      field(binary_part(s, 6, 4)),
      field(binary_part(s, 10, 2)),
      field(binary_part(s, 12, 2))
    ) ->
      {:error, :date}

    true ->
      # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
      # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
      weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
      # The weighted sum modulo 11 selects the check character.
      index = rem(weighted_sum(digits_of(binary_part(s, 0, 17)), weights), 11)
      # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
      # down to 2. The selected character must equal the 18th, else Checksum.
      if :binary.at("10X98765432", index) == :binary.at(s, 17),
        do: :ok,
        else: {:error, :checksum}
  end
end

defp compact_unchecked(value) do
  # The number has no separators to strip, so the value is used exactly as given.
  value
end
# TESTS
test "covers worked cases" do
  expect("01010519491231002X", :checksum)
end

test "checks check x and leap years" do
  expect("11010519491231002X", :ok)
  expect("110105200002290021", :ok)
  expect("11010519000229002X", :date)
  expect("11010519491231002x", :characters)
  expect("110105491231002", :length)
end
