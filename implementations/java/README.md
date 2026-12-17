# zhongguo-jumin-shenfenzheng-haoma-with-java

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>zhongguo-jumin-shenfenzheng-haoma-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:zhongguo-jumin-shenfenzheng-haoma-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.zhongguo_jumin_shenfenzheng_haoma` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma;

// A well-formed value passes.
ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X"); // Optional.empty
ZhongguoJuminShenfenzhengHaoma.isValid("11010519491231002X"); // true

// A malformed value fails with the rule it broke.
ZhongguoJuminShenfenzhengHaoma.validate("\u00a71010519491231002X"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "11010519491231002X";
if (ZhongguoJuminShenfenzhengHaoma.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(ZhongguoJuminShenfenzhengHaoma.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = ZhongguoJuminShenfenzhengHaoma.validate("\u00a71010519491231002X");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

ZhongguoJuminShenfenzhengHaoma id = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X");
assertEquals("11010519491231002X", id.value());
assertEquals("stored 18 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("11010519491231002X", ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X"));
```

### 5. Check many values at once

```java
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("11010519491231002X", "\u00a71010519491231002X", "");
List<String> accepted = inputs.stream().filter(ZhongguoJuminShenfenzhengHaoma::isValid).toList();
assertEquals(List.of("11010519491231002X"), accepted);

long problems = inputs.stream().map(ZhongguoJuminShenfenzhengHaoma::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ErrorKind;
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> ZhongguoJuminShenfenzhengHaoma.parse("\u00a71010519491231002X"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(ZhongguoJuminShenfenzhengHaoma.tryParse("\u00a71010519491231002X").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `11010519491231002X` | `Optional.empty()` |
| `11010519491331002X` | `Optional.of(ErrorKind.DATE)` |
| `11010519491231002` | `Optional.of(ErrorKind.LENGTH)` |
| `01010519491231002X` | `Optional.of(ErrorKind.CHECKSUM)` |
| `110105200002290021` | `Optional.empty()` |
| `11010519000229002X` | `Optional.of(ErrorKind.DATE)` |
| `11010519491231002x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `110105491231002` | `Optional.of(ErrorKind.LENGTH)` |
| `§1010519491231002X` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `ZhongguoJuminShenfenzhengHaoma.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `ZhongguoJuminShenfenzhengHaoma.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `ZhongguoJuminShenfenzhengHaoma.compact(String) : String` | The normalized form that is validated and stored. |
| `ZhongguoJuminShenfenzhengHaoma` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
