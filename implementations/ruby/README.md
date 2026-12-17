# zhongguo-jumin-shenfenzheng-haoma-with-ruby

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

## Introduction

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

**Where to find it:** Printed on the Resident Identity Card (居民身份证) and required for essentially all administrative services in China, including medical insurance enrolment.

| | |
|---|---|
| Country | China (中国 (Zhongguo)), ISO 3166 code `CN` |
| Identifier | Resident Identity Card Number |
| Native name | 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-zhongguo-jumin-shenfenzheng-haoma
```

Or in a Gemfile:

```ruby
gem "publicprojects-zhongguo-jumin-shenfenzheng-haoma"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"`; everything lives in the module `PublicProjects::ZhongguoJuminShenfenzhengHaoma`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

# A well-formed value passes.
PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X") # => nil
PublicProjects::ZhongguoJuminShenfenzhengHaoma.valid?("11010519491231002X") # => true

# A malformed value fails with the rule it broke.
PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

typed = "11010519491231002X"
PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate(typed) # => nil
PublicProjects::ZhongguoJuminShenfenzhengHaoma.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

number = PublicProjects::ZhongguoJuminShenfenzhengHaoma::Identifier.parse("11010519491231002X")
number.value # => "11010519491231002X"
number.to_s # => "11010519491231002X"
"stored #{number.value.length} characters" # => "stored 18 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

PublicProjects::ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X") # => "11010519491231002X"
```

### 5. Check many values at once

```ruby
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

inputs = ["11010519491231002X", "§1010519491231002X", ""]
inputs.select { |value| PublicProjects::ZhongguoJuminShenfenzhengHaoma.valid?(value) } # => ["11010519491231002X"]
inputs.count { |value| PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

error =
  begin
    PublicProjects::ZhongguoJuminShenfenzhengHaoma::Identifier.parse("§1010519491231002X")
  rescue PublicProjects::ZhongguoJuminShenfenzhengHaoma::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::ZhongguoJuminShenfenzhengHaoma.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::ZhongguoJuminShenfenzhengHaoma::Identifier.try_parse("§1010519491231002X") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `11010519491231002X` | `nil` |
| `11010519491331002X` | `:date` |
| `11010519491231002` | `:length` |
| `01010519491231002X` | `:checksum` |
| `110105200002290021` | `nil` |
| `11010519000229002X` | `:date` |
| `11010519491231002x` | `:characters` |
| `110105491231002` | `:length` |
| `§1010519491231002X` | `:characters` |

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Validation rules

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11010519491231002x` |
| `:length` | too few or too many characters once separators are removed | `11010519491231002` |
| `:date` | the embedded date of birth is not a real calendar date | `11010519491331002X` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `01010519491231002X` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::ZhongguoJuminShenfenzhengHaoma.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::ZhongguoJuminShenfenzhengHaoma.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::ZhongguoJuminShenfenzhengHaoma.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::ZhongguoJuminShenfenzhengHaoma::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::ZhongguoJuminShenfenzhengHaoma::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::ZhongguoJuminShenfenzhengHaoma::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `zhongguo-jumin-shenfenzheng-haoma` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
