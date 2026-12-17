# zhongguo-jumin-shenfenzheng-haoma-with-c

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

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

Copy `include/zhongguo_jumin_shenfenzheng_haoma.h` and `src/zhongguo_jumin_shenfenzheng_haoma.c` into your project, or build the static library:

```sh
make            # build/libzhongguo_jumin_shenfenzheng_haoma.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "zhongguo_jumin_shenfenzheng_haoma.h"`.

## Quick start

```c
#include "zhongguo_jumin_shenfenzheng_haoma.h"

/* A well-formed value passes. */
zhongguo_jumin_shenfenzheng_haoma_validate("11010519491231002X"); /* ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK */
zhongguo_jumin_shenfenzheng_haoma_is_valid("11010519491231002X"); /* true */

/* A malformed value fails with the rule it broke. */
zhongguo_jumin_shenfenzheng_haoma_validate("§1010519491231002X"); /* ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "zhongguo_jumin_shenfenzheng_haoma.h"

void example_validate(void) {
    const char *typed = "11010519491231002X";
    if (zhongguo_jumin_shenfenzheng_haoma_validate(typed) == ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK) {
        /* Accept the value. */
    }
    assert(zhongguo_jumin_shenfenzheng_haoma_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "zhongguo_jumin_shenfenzheng_haoma.h"

static const char *message(zhongguo_jumin_shenfenzheng_haoma_result result) {
    switch (result) {
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK:
        return "";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH:
        return "This number has the wrong number of characters.";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE:
        return "The date of birth in this number is not a real date.";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(zhongguo_jumin_shenfenzheng_haoma_validate("§1010519491231002X")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "zhongguo_jumin_shenfenzheng_haoma.h"

void example_parse(void) {
    zhongguo_jumin_shenfenzheng_haoma_value id;
    if (zhongguo_jumin_shenfenzheng_haoma_parse("11010519491231002X", &id) == ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "11010519491231002X") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "zhongguo_jumin_shenfenzheng_haoma.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = zhongguo_jumin_shenfenzheng_haoma_compact("11010519491231002X", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "11010519491231002X") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "zhongguo_jumin_shenfenzheng_haoma.h"

void example_many(void) {
    const char *inputs[] = {"11010519491231002X", "§1010519491231002X", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (zhongguo_jumin_shenfenzheng_haoma_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "zhongguo_jumin_shenfenzheng_haoma.h"

void example_describe(void) {
    zhongguo_jumin_shenfenzheng_haoma_result result = zhongguo_jumin_shenfenzheng_haoma_validate("§1010519491231002X");
    assert(result == ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(zhongguo_jumin_shenfenzheng_haoma_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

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

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Validation rules

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11010519491231002x` |
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH` | too few or too many characters once separators are removed | `11010519491231002` |
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE` | the embedded date of birth is not a real calendar date | `11010519491331002X` |
| `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `01010519491231002X` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_validate(const char *value)` | Check a value: `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK`, or the kind of the first rule it broke. |
| `bool zhongguo_jumin_shenfenzheng_haoma_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t zhongguo_jumin_shenfenzheng_haoma_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `zhongguo_jumin_shenfenzheng_haoma_validate_n`, `zhongguo_jumin_shenfenzheng_haoma_is_valid_n`, `zhongguo_jumin_shenfenzheng_haoma_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_parse(const char *value, zhongguo_jumin_shenfenzheng_haoma_value *out)` | Validate and keep the compact form in a `zhongguo_jumin_shenfenzheng_haoma_value`. |
| `const char *zhongguo_jumin_shenfenzheng_haoma_describe(zhongguo_jumin_shenfenzheng_haoma_result result)` | A short description of the rule, which never contains any part of the input. |
| `zhongguo_jumin_shenfenzheng_haoma_result` | `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK` (0), `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS`, `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH`, `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM`, `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE`, `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `zhongguo_jumin_shenfenzheng_haoma_` or `ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/zhongguo_jumin_shenfenzheng_haoma.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
