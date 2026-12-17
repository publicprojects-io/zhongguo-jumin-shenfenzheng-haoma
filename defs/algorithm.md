## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).
For this number that is the value exactly as given, with nothing removed (see Custom
normalization below).

1. **Characters.** `s` must be non-empty, every character except the last must be an ASCII
   digit, and the last character must be an ASCII digit or the upper-case letter `X`; else report
   `Characters`. A lower-case `x`, a space, a dash or any other character is `Characters`.
2. **Length.** `len(s)` must be 18, else report `Length`. After step 1 `s` is all ASCII. The old
   15-digit form is `Length`.
3. **Birth date.** `is_calendar_date(field(s[6..10]), field(s[10..12]), field(s[12..14]))` must
   hold (full year at positions 6-9, month 10-11, day 12-13; leap years are exact), else report
   `Date`. The region code (positions 0-5) and the sequence number (14-16) are not checked.
4. **Check character.** Let `index = weighted_sum(digits_of(s[0..17]), [7, 9, 10, 5, 8, 4, 2, 1,
   6, 3, 7, 9, 10, 5, 8, 4, 2]) mod 11` (ISO 7064 MOD 11-2 weights, 2^(17-i) mod 11). The
   character at `index` in `10X98765432` must equal `s[17]`, else report `Checksum`.
5. Accept.

### Check-character table

| `index` | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Check | 1 | 0 | X | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 |

## Pseudocode

```text
function validate_compact(s):
    if len(s) == 0:
        report Characters                      # Characters
    for each character c in s[0..len(s) - 1]:
        if c is not an ASCII digit:
            report Characters                  # Characters
    last = s[len(s) - 1]
    if last is not an ASCII digit and last != 'X':
        report Characters                      # Characters
    if len(s) != 18:
        report Length                          # Length
    if not is_calendar_date(field(s[6..10]), field(s[10..12]), field(s[12..14])):
        report Date                            # Date
    weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    index = weighted_sum(digits_of(s[0..17]), weights) mod 11
    if "10X98765432"[index] != s[17]:
        report Checksum                        # Checksum
    accept
```

## Custom normalization

`compact(value)` returns `value` unchanged: no separators or spaces are removed and no case is
changed. This replaces the default rule, so a value with a space, dot, dash or slash, or with a
lower-case `x`, is reported as `Characters`.

```text
function compact(value):
    return value
```

## Notes

- Non-ASCII input: the character test is byte-wise and the UTF-8 bytes of a non-ASCII character
  are never ASCII digits or `X`, so non-ASCII input is always `Characters`, whatever its length.
- `X` is only allowed last; an `X` anywhere else is `Characters`.
- The year is any four digits: `is_calendar_date` accepts year 0000 (a leap year by the
  400 rule) and years far in the future; only the month and day are constrained.
- Worked example: `11010519491231002X`: date 1949-12-31; the weighted sum of the first 17 digits
  is 167, and 167 mod 11 = 2, which selects `X`, matching the last character.
