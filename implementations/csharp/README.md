# PublicProjects.ZhongguoJuminShenfenzhengHaoma

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.ZhongguoJuminShenfenzhengHaoma
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
ZhongguoJuminShenfenzhengHaoma.Validate("11010519491231002X"); // null
ZhongguoJuminShenfenzhengHaoma.IsValid("11010519491231002X"); // true

// A malformed value fails with the rule it broke.
ZhongguoJuminShenfenzhengHaoma.Validate("\u00a71010519491231002X"); // ZhongguoJuminShenfenzhengHaomaError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "11010519491231002X";
if (ZhongguoJuminShenfenzhengHaoma.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(ZhongguoJuminShenfenzhengHaoma.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(ZhongguoJuminShenfenzhengHaomaError error) => error switch
{
        ZhongguoJuminShenfenzhengHaomaError.Characters => "This number contains characters that are not allowed.",
        ZhongguoJuminShenfenzhengHaomaError.Length => "This number has the wrong number of characters.",
        ZhongguoJuminShenfenzhengHaomaError.Checksum => "This number looks mistyped: its check digit does not match.",
        ZhongguoJuminShenfenzhengHaomaError.Date => "The date of birth in this number is not a real date.",
        ZhongguoJuminShenfenzhengHaomaError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = ZhongguoJuminShenfenzhengHaoma.Validate("\u00a71010519491231002X");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(ZhongguoJuminShenfenzhengHaoma id) => $"stored {id.Value.Length} characters";

var id = ZhongguoJuminShenfenzhengHaoma.Parse("11010519491231002X");
Assert.Equal("11010519491231002X", id.Value);
Assert.Equal("stored 18 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("11010519491231002X", ZhongguoJuminShenfenzhengHaoma.Compact("11010519491231002X"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["11010519491231002X", "\u00a71010519491231002X", ""];
var accepted = inputs.Where(ZhongguoJuminShenfenzhengHaoma.IsValid).ToArray();
Assert.Equal(new[] { "11010519491231002X" }, accepted);

var problems = inputs.Select(ZhongguoJuminShenfenzhengHaoma.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<ZhongguoJuminShenfenzhengHaomaException>(() => ZhongguoJuminShenfenzhengHaoma.Parse("\u00a71010519491231002X"));
Assert.Equal(ZhongguoJuminShenfenzhengHaomaError.Characters, thrown.Error);
Assert.False(ZhongguoJuminShenfenzhengHaoma.TryParse("\u00a71010519491231002X", out _));
```

## Examples

Every row below is a test in this package.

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

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Validation rules

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ZhongguoJuminShenfenzhengHaomaError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11010519491231002x` |
| `ZhongguoJuminShenfenzhengHaomaError.Length` | too few or too many characters once separators are removed | `11010519491231002` |
| `ZhongguoJuminShenfenzhengHaomaError.Date` | the embedded date of birth is not a real calendar date | `11010519491331002X` |
| `ZhongguoJuminShenfenzhengHaomaError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `01010519491231002X` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ZhongguoJuminShenfenzhengHaoma.Validate(string) : ZhongguoJuminShenfenzhengHaomaError?` | Check a value; on failure, name the rule it broke. |
| `ZhongguoJuminShenfenzhengHaoma.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `ZhongguoJuminShenfenzhengHaoma.Compact(string) : string` | The normalized form that is validated and stored. |
| `ZhongguoJuminShenfenzhengHaoma` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `ZhongguoJuminShenfenzhengHaomaError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `ZhongguoJuminShenfenzhengHaoma.Describe(ZhongguoJuminShenfenzhengHaomaError) : string` | A fixed description of each error kind. |
| `ZhongguoJuminShenfenzhengHaomaException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
