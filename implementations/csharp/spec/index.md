# Spec: Resident Identity Card Number (China) — C#

- **Package**: `PublicProjects.ZhongguoJuminShenfenzhengHaoma`
- **Source**: [`src/PublicProjects.ZhongguoJuminShenfenzhengHaoma/ZhongguoJuminShenfenzhengHaoma.cs`](../src/PublicProjects.ZhongguoJuminShenfenzhengHaoma/ZhongguoJuminShenfenzhengHaoma.cs)
- **Status**: implemented
- **Twin**: the Rust crate `zhongguo-jumin-shenfenzheng-haoma`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `zhongguo-jumin-shenfenzheng-haoma` components and validator; [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `ZhongguoJuminShenfenzhengHaoma.Compact(string value) : string`

- The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `11010519491231002X` | `11010519491231002X` |

## Contract

### `ZhongguoJuminShenfenzhengHaoma.Validate(string value) : ZhongguoJuminShenfenzhengHaomaError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).
- The rules are tried in this order and the first broken is returned:

1. `ZhongguoJuminShenfenzhengHaomaError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ZhongguoJuminShenfenzhengHaomaError.Length`: too few or too many characters once separators are removed.
3. `ZhongguoJuminShenfenzhengHaomaError.Date`: the embedded date of birth is not a real calendar date.
4. `ZhongguoJuminShenfenzhengHaomaError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ZhongguoJuminShenfenzhengHaomaError.K`).

- `ZhongguoJuminShenfenzhengHaoma.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `ZhongguoJuminShenfenzhengHaoma.Parse(x)` throws `ZhongguoJuminShenfenzhengHaomaException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `ZhongguoJuminShenfenzhengHaoma.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ZhongguoJuminShenfenzhengHaomaError.Characters` | `characters that cannot appear in this identifier` | yes |
| `ZhongguoJuminShenfenzhengHaomaError.Length` | `the wrong number of characters` | yes |
| `ZhongguoJuminShenfenzhengHaomaError.Checksum` | `the check digit or check letter does not match` | yes |
| `ZhongguoJuminShenfenzhengHaomaError.Date` | `an embedded date that is not a real calendar date` | yes |
| `ZhongguoJuminShenfenzhengHaomaError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `11010519491231002X` | `null` |
| `11010519491331002X` | `ZhongguoJuminShenfenzhengHaomaError.Date` |
| `11010519491231002` | `ZhongguoJuminShenfenzhengHaomaError.Length` |
| `01010519491231002X` | `ZhongguoJuminShenfenzhengHaomaError.Checksum` |
| `110105200002290021` | `null` |
| `11010519000229002X` | `ZhongguoJuminShenfenzhengHaomaError.Date` |
| `11010519491231002x` | `ZhongguoJuminShenfenzhengHaomaError.Characters` |
| `110105491231002` | `ZhongguoJuminShenfenzhengHaomaError.Length` |
| `§1010519491231002X` | `ZhongguoJuminShenfenzhengHaomaError.Characters` |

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
2. the code in `src/PublicProjects.ZhongguoJuminShenfenzhengHaoma/ZhongguoJuminShenfenzhengHaoma.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` component documentation.
