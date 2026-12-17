# zhongguo-jumin-shenfenzheng-haoma-with-go

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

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
go get github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go
```

The module needs Go 1.22 or later. Import it as `zhongguo_jumin_shenfenzheng_haoma "github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
zhongguo_jumin_shenfenzheng_haoma.Validate("11010519491231002X") // nil
zhongguo_jumin_shenfenzheng_haoma.IsValid("11010519491231002X") // true

// A malformed value fails with the rule it broke.
errors.Is(zhongguo_jumin_shenfenzheng_haoma.Validate("§1010519491231002X"), zhongguo_jumin_shenfenzheng_haoma.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	zhongguo_jumin_shenfenzheng_haoma "github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go"
)

func main() {
	typed := "11010519491231002X"
	if err := zhongguo_jumin_shenfenzheng_haoma.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	zhongguo_jumin_shenfenzheng_haoma "github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, zhongguo_jumin_shenfenzheng_haoma.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, zhongguo_jumin_shenfenzheng_haoma.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, zhongguo_jumin_shenfenzheng_haoma.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, zhongguo_jumin_shenfenzheng_haoma.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, zhongguo_jumin_shenfenzheng_haoma.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(zhongguo_jumin_shenfenzheng_haoma.Validate("§1010519491231002X")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	zhongguo_jumin_shenfenzheng_haoma "github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go"
)

func main() {
	id, err := zhongguo_jumin_shenfenzheng_haoma.Parse("11010519491231002X")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 11010519491231002X
	// stored 18 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	zhongguo_jumin_shenfenzheng_haoma "github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go"
)

func main() {
	fmt.Println(zhongguo_jumin_shenfenzheng_haoma.Compact("11010519491231002X"))
	// Output:
	// 11010519491231002X
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	zhongguo_jumin_shenfenzheng_haoma "github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go"
)

func main() {
	inputs := []string{"11010519491231002X", "§1010519491231002X", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if zhongguo_jumin_shenfenzheng_haoma.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	zhongguo_jumin_shenfenzheng_haoma "github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/implementations/go"
)

func main() {
	_, err := zhongguo_jumin_shenfenzheng_haoma.Parse("§1010519491231002X")
	var kind zhongguo_jumin_shenfenzheng_haoma.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == zhongguo_jumin_shenfenzheng_haoma.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `11010519491231002X` | `nil` |
| `11010519491331002X` | `zhongguo_jumin_shenfenzheng_haoma.Date` |
| `11010519491231002` | `zhongguo_jumin_shenfenzheng_haoma.Length` |
| `01010519491231002X` | `zhongguo_jumin_shenfenzheng_haoma.Checksum` |
| `110105200002290021` | `nil` |
| `11010519000229002X` | `zhongguo_jumin_shenfenzheng_haoma.Date` |
| `11010519491231002x` | `zhongguo_jumin_shenfenzheng_haoma.Characters` |
| `110105491231002` | `zhongguo_jumin_shenfenzheng_haoma.Length` |
| `§1010519491231002X` | `zhongguo_jumin_shenfenzheng_haoma.Characters` |

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Validation rules

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11010519491231002x` |
| `Length` | too few or too many characters once separators are removed | `11010519491231002` |
| `Date` | the embedded date of birth is not a real calendar date | `11010519491331002X` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `01010519491231002X` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `ZhongguoJuminShenfenzhengHaoma` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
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
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
