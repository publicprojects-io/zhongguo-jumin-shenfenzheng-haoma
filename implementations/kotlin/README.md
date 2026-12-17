# zhongguo-jumin-shenfenzheng-haoma-with-kotlin

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:zhongguo-jumin-shenfenzheng-haoma-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>zhongguo-jumin-shenfenzheng-haoma-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.zhongguo_jumin_shenfenzheng_haoma`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma

// A well-formed value passes.
ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X") // null
ZhongguoJuminShenfenzhengHaoma.isValid("11010519491231002X") // true

// A malformed value fails with the rule it broke.
ZhongguoJuminShenfenzhengHaoma.validate("\u00a71010519491231002X") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException
import kotlin.test.*

val typed = "11010519491231002X"
if (ZhongguoJuminShenfenzhengHaoma.validate(typed) == null) {
    // Accept the value.
}
assertTrue(ZhongguoJuminShenfenzhengHaoma.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = ZhongguoJuminShenfenzhengHaoma.validate("\u00a71010519491231002X")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException
import kotlin.test.*

val id = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X")
assertEquals("11010519491231002X", id.value)
assertEquals("stored 18 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException
import kotlin.test.*

assertEquals("11010519491231002X", ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException
import kotlin.test.*

val inputs = listOf("11010519491231002X", "\u00a71010519491231002X", "")
val accepted = inputs.filter { ZhongguoJuminShenfenzhengHaoma.isValid(it) }
assertEquals(listOf("11010519491231002X"), accepted)

val problems = inputs.mapNotNull { ZhongguoJuminShenfenzhengHaoma.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { ZhongguoJuminShenfenzhengHaoma.parse("\u00a71010519491231002X") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(ZhongguoJuminShenfenzhengHaoma.parseOrNull("\u00a71010519491231002X"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `11010519491231002X` | `null` |
| `11010519491331002X` | `ErrorKind.DATE` |
| `11010519491231002` | `ErrorKind.LENGTH` |
| `01010519491231002X` | `ErrorKind.CHECKSUM` |
| `110105200002290021` | `null` |
| `11010519000229002X` | `ErrorKind.DATE` |
| `11010519491231002x` | `ErrorKind.CHARACTERS` |
| `110105491231002` | `ErrorKind.LENGTH` |
| `§1010519491231002X` | `ErrorKind.CHARACTERS` |

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Validation rules

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11010519491231002x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `11010519491231002` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `11010519491331002X` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `01010519491231002X` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ZhongguoJuminShenfenzhengHaoma.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `ZhongguoJuminShenfenzhengHaoma.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `ZhongguoJuminShenfenzhengHaoma.compact(value: String): String` | The normalized form that is validated and stored. |
| `ZhongguoJuminShenfenzhengHaoma` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `ZhongguoJuminShenfenzhengHaoma` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
