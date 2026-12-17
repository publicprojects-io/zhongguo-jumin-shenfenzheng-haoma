# zhongguo-jumin-shenfenzheng-haoma-with-php

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust): same rules, same results.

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
composer require publicprojects/zhongguo-jumin-shenfenzheng-haoma-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\ZhongguoJuminShenfenzhengHaoma`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;

// A well-formed value passes.
ZhongguoJuminShenfenzhengHaoma::validate('11010519491231002X'); // null
ZhongguoJuminShenfenzhengHaoma::isValid('11010519491231002X'); // true

// A malformed value fails with the rule it broke.
ZhongguoJuminShenfenzhengHaoma::validate('§1010519491231002X'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;

$typed = '11010519491231002X';
if (ZhongguoJuminShenfenzhengHaoma::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = ZhongguoJuminShenfenzhengHaoma::validate('§1010519491231002X');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;

$id = ZhongguoJuminShenfenzhengHaoma::parse('11010519491231002X');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 11010519491231002X
// stored 18 characters
```

### 4. Normalize before storing

```php
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;

echo ZhongguoJuminShenfenzhengHaoma::compact('11010519491231002X'), "\n";

// Prints:
// 11010519491231002X
```

### 5. Check many values at once

```php
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;

$inputs = ['11010519491231002X', '§1010519491231002X', ''];
$accepted = array_values(array_filter($inputs, ZhongguoJuminShenfenzhengHaoma::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\IdentifierException;

try {
    ZhongguoJuminShenfenzhengHaoma::parse('§1010519491231002X');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo ZhongguoJuminShenfenzhengHaoma::tryParse('§1010519491231002X') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `11010519491231002X` | `null` |
| `11010519491331002X` | `ErrorKind::Date` |
| `11010519491231002` | `ErrorKind::Length` |
| `01010519491231002X` | `ErrorKind::Checksum` |
| `110105200002290021` | `null` |
| `11010519000229002X` | `ErrorKind::Date` |
| `11010519491231002x` | `ErrorKind::Characters` |
| `110105491231002` | `ErrorKind::Length` |
| `§1010519491231002X` | `ErrorKind::Characters` |

## Format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Validation rules

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11010519491231002x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `11010519491231002` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `11010519491331002X` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `01010519491231002X` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ZhongguoJuminShenfenzhengHaoma::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `ZhongguoJuminShenfenzhengHaoma::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `ZhongguoJuminShenfenzhengHaoma::compact(string $value): string` | The normalized form that is validated and stored. |
| `ZhongguoJuminShenfenzhengHaoma` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
| `ErrorKind` | A string-backed enum: `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `InvalidArgumentException`. |

Every method takes a `string` under `declare(strict_types=1)`; a non-string is a `TypeError`, not invalid data. Full documentation is in the PHPDoc comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the PHPDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `declare(strict_types=1)` in every file; checked by PHPStan at its highest level; the class is final and immutable.
- **Bytes, like Rust.** PHP strings are bytes, as Rust's are, so the validator reads them byte by byte with ASCII-only tests; no `mbstring` needed.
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
composer install
vendor/bin/phpunit   # unit tests, worked examples and the README examples
```

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
