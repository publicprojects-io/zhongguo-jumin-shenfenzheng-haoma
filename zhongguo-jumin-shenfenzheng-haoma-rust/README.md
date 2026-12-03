# zhongguo-jumin-shenfenzheng-haoma

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

**Where to find it:** Printed on the Resident Identity Card (居民身份证) and required for essentially all administrative services in China, including medical insurance enrolment.

| | |
|---|---|
| Country | China (中国 (Zhongguo)), ISO 3166 code `CN` |
| Identifier | Resident Identity Card Number |
| Native name | 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
zhongguo-jumin-shenfenzheng-haoma = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use zhongguo_jumin_shenfenzheng_haoma::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("11010519491231002X"), Ok(()));
assert!(is_valid("11010519491231002X"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§1010519491231002X"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.

```rust
use zhongguo_jumin_shenfenzheng_haoma::validate;

let typed = "11010519491231002X";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use zhongguo_jumin_shenfenzheng_haoma::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§1010519491231002X").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`ZhongguoJuminShenfenzhengHaoma` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use zhongguo_jumin_shenfenzheng_haoma::ZhongguoJuminShenfenzhengHaoma;

fn record(id: &ZhongguoJuminShenfenzhengHaoma) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: ZhongguoJuminShenfenzhengHaoma = "11010519491231002X".parse().unwrap();
assert_eq!(id.as_str(), "11010519491231002X");
println!("{}", record(&id));
```

`ZhongguoJuminShenfenzhengHaoma` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.

```rust
use zhongguo_jumin_shenfenzheng_haoma::compact;

assert_eq!(compact("11010519491231002X"), "11010519491231002X");
```

### 5. Check many values at once

```rust
use zhongguo_jumin_shenfenzheng_haoma::{is_valid, validate};

let inputs = ["11010519491231002X", "§1010519491231002X", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["11010519491231002X"]);

let problems: Vec<String> = inputs
    .into_iter()
    .filter_map(|value| validate(value).err())
    .map(|error| error.to_string())
    .collect();
assert_eq!(problems.len(), 2);
```

## Examples

Every row below is a test in this crate.

| Input | Result |
|---|---|
| `11010519491231002X` | `Ok(())` |
| `11010519491331002X` | `Err(Error::Date)` |
| `11010519491231002` | `Err(Error::Length)` |
| `01010519491231002X` | `Err(Error::Checksum)` |
| `110105200002290021` | `Ok(())` |
| `11010519000229002X` | `Err(Error::Date)` |
| `11010519491231002x` | `Err(Error::Characters)` |
| `110105491231002` | `Err(Error::Length)` |
| `§1010519491231002X` | `Err(Error::Characters)` |

```rust
use zhongguo_jumin_shenfenzheng_haoma::{validate, Error};

assert_eq!(validate("11010519491231002X"), Ok(()));
assert_eq!(validate("11010519491331002X"), Err(Error::Date));
assert_eq!(validate("11010519491231002"), Err(Error::Length));
assert_eq!(validate("01010519491231002X"), Err(Error::Checksum));
assert_eq!(validate("110105200002290021"), Ok(()));
assert_eq!(validate("11010519000229002X"), Err(Error::Date));
assert_eq!(validate("11010519491231002x"), Err(Error::Characters));
assert_eq!(validate("110105491231002"), Err(Error::Length));
assert_eq!(validate("§1010519491231002X"), Err(Error::Characters));
```

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Validation rules

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11010519491231002x` |
| `Error::Length` | too few or too many characters once separators are removed | `11010519491231002` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `11010519491331002X` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `01010519491231002X` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `ZhongguoJuminShenfenzhengHaoma` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
| `Error` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `Display` and `std::error::Error`. |

Full documentation is in the rustdoc: `cargo doc --open`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the rustdoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** `validate` returns for every `&str`, including empty strings and any Unicode; it
  never panics. A test feeds it multi-byte characters at every position.
- **Standalone.** The crate has no dependencies and shares no code with the other identifier
  crates in its family: it carries its own copy of every helper it uses.
- **Strict lints.** `unsafe` is forbidden; missing documentation and every Clippy pedantic lint
  are errors.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This crate never logs, stores or transmits anything, and its errors carry no part of
the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
cargo test                        # unit tests, doctests and the README examples
cargo clippy --all-targets        # pedantic lints are denied
cargo doc --no-deps --open
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
