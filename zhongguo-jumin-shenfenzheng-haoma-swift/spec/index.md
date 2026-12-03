# Spec: Resident Identity Card Number (China) — Swift

- **Package**: `zhongguo-jumin-shenfenzheng-haoma-with-swift`
- **Source**: [`Sources/PublicProjectsZhongguoJuminShenfenzhengHaoma/ZhongguoJuminShenfenzhengHaoma.swift`](../Sources/PublicProjectsZhongguoJuminShenfenzhengHaoma/ZhongguoJuminShenfenzhengHaoma.swift)
- **Status**: implemented
- **Twin**: the Rust crate `zhongguo-jumin-shenfenzheng-haoma`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `zhongguo-jumin-shenfenzheng-haoma` components and validator; [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | China (中国 (Zhongguo)) |
| ISO 3166 code | `CN` |
| Identifier | Resident Identity Card Number |
| Native name | 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) |
| Check digit | yes |

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

Where a person finds it: Printed on the Resident Identity Card (居民身份证) and required for essentially all administrative services in China, including medical insurance enrolment.

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Normalization

### `ZhongguoJuminShenfenzhengHaoma.compact(_ value: String) -> String`

- The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `11010519491231002X` | `11010519491231002X` |

## Contract

### `ZhongguoJuminShenfenzhengHaoma.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.
3. `.date`: the embedded date of birth is not a real calendar date.
4. `.checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `"K"`).

- `validate` returns either `nil` or an `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `nil`.
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `ZhongguoJuminShenfenzhengHaoma` holding `compact(x)`. `ZhongguoJuminShenfenzhengHaoma(x)` is `nil` exactly when `parse(x)` throws.
- `ZhongguoJuminShenfenzhengHaoma.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | yes |
| `.date` | `an embedded date that is not a real calendar date` | yes |
| `.structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `11010519491231002X` | `nil` |
| `11010519491331002X` | `.date` |
| `11010519491231002` | `.length` |
| `01010519491231002X` | `.checksum` |
| `110105200002290021` | `nil` |
| `11010519000229002X` | `.date` |
| `11010519491231002x` | `.characters` |
| `110105491231002` | `.length` |
| `§1010519491231002X` | `.characters` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `Sources/PublicProjectsZhongguoJuminShenfenzhengHaoma/ZhongguoJuminShenfenzhengHaoma.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` component documentation.
