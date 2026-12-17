# zhongguo-jumin-shenfenzheng-haoma-with-elixir

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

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

Add the package to the dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:zhongguo_jumin_shenfenzheng_haoma, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.ZhongguoJuminShenfenzhengHaoma`.

## Quick start

```elixir
iex> alias PublicProjects.ZhongguoJuminShenfenzhengHaoma
iex> ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X")
:ok
iex> ZhongguoJuminShenfenzhengHaoma.valid?("11010519491231002X")
true
iex> ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.ZhongguoJuminShenfenzhengHaoma
iex> typed = "11010519491231002X"
iex> ZhongguoJuminShenfenzhengHaoma.validate(typed)
:ok
iex> ZhongguoJuminShenfenzhengHaoma.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.ZhongguoJuminShenfenzhengHaoma
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.ZhongguoJuminShenfenzhengHaoma
iex> {:ok, id} = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X")
iex> to_string(id)
"11010519491231002X"
iex> byte_size(to_string(id))
18
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.ZhongguoJuminShenfenzhengHaoma
iex> ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X")
"11010519491231002X"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.ZhongguoJuminShenfenzhengHaoma
iex> Enum.split_with(["11010519491231002X", "§1010519491231002X", ""], &ZhongguoJuminShenfenzhengHaoma.valid?/1)
{["11010519491231002X"], ["§1010519491231002X", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.ZhongguoJuminShenfenzhengHaoma
iex> ZhongguoJuminShenfenzhengHaoma.parse("§1010519491231002X")
{:error, :characters}
iex> ZhongguoJuminShenfenzhengHaoma.parse!("§1010519491231002X")
** (PublicProjects.ZhongguoJuminShenfenzhengHaoma.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `11010519491231002X` | `:ok` |
| `11010519491331002X` | `{:error, :date}` |
| `11010519491231002` | `{:error, :length}` |
| `01010519491231002X` | `{:error, :checksum}` |
| `110105200002290021` | `:ok` |
| `11010519000229002X` | `{:error, :date}` |
| `11010519491231002x` | `{:error, :characters}` |
| `110105491231002` | `{:error, :length}` |
| `§1010519491231002X` | `{:error, :characters}` |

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
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.ZhongguoJuminShenfenzhengHaoma{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.ZhongguoJuminShenfenzhengHaoma{}`, or raises `PublicProjects.ZhongguoJuminShenfenzhengHaoma.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.ZhongguoJuminShenfenzhengHaoma{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.ZhongguoJuminShenfenzhengHaoma.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.ZhongguoJuminShenfenzhengHaoma` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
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
mix test                          # unit tests, doctests, worked examples and the README examples
mix compile --warnings-as-errors
mix format --check-formatted
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
