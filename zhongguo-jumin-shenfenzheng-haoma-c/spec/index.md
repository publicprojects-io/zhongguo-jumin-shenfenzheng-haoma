# Spec: Resident Identity Card Number (China) — C

- **Package**: `zhongguo-jumin-shenfenzheng-haoma-with-c`
- **Source**: [`src/zhongguo_jumin_shenfenzheng_haoma.c`](../src/zhongguo_jumin_shenfenzheng_haoma.c)
- **Status**: implemented
- **Twin**: the Rust crate `zhongguo-jumin-shenfenzheng-haoma`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `zhongguo-jumin-shenfenzheng-haoma` components and validator; [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `size_t zhongguo_jumin_shenfenzheng_haoma_compact(const char *value, char *out, size_t out_size)`

- The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `11010519491231002X` | `11010519491231002X` |

## Contract

### `zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).
- The rules are tried in this order and the first broken is returned:

1. `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH`: too few or too many characters once separators are removed.
3. `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE`: the embedded date of birth is not a real calendar date.
4. `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK`, `Err(Error::K)` ↔ `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_K`).

- `zhongguo_jumin_shenfenzheng_haoma_validate` returns `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK` (zero) or exactly one of the five error kinds; `NULL` gives `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS`.
- `zhongguo_jumin_shenfenzheng_haoma_is_valid(x)` is true exactly when `zhongguo_jumin_shenfenzheng_haoma_validate(x)` is `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK`.
- `zhongguo_jumin_shenfenzheng_haoma_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `zhongguo_jumin_shenfenzheng_haoma_parse(x, &v)` returns what `zhongguo_jumin_shenfenzheng_haoma_validate(x)` returns; on `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `zhongguo_jumin_shenfenzheng_haoma_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH` | `the wrong number of characters` | yes |
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE` | `an embedded date that is not a real calendar date` | yes |
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `11010519491231002X` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK` |
| `11010519491331002X` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE` |
| `11010519491231002` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH` |
| `01010519491231002X` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM` |
| `110105200002290021` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK` |
| `11010519000229002X` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE` |
| `11010519491231002x` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS` |
| `110105491231002` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH` |
| `§1010519491231002X` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS` |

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
2. the code in `src/zhongguo_jumin_shenfenzheng_haoma.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` component documentation.
