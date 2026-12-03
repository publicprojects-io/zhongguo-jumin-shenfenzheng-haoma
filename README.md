# Resident Identity Card Number (China)

Validate the **Resident Identity Card Number** of **China** — 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | China (中国 (Zhongguo)), ISO 3166 code `CN` |
| Identifier | Resident Identity Card Number |
| Native name | 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) |
| Example | `11010519491231002X` (compact form `11010519491231002X`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

**Where to find it:** Printed on the Resident Identity Card (居民身份证) and required for essentially all administrative services in China, including medical insurance enrolment.

## Format and validation rules

**Format:** Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

**Rules:** Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/zhongguo-jumin-shenfenzheng-haoma-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/zhongguo-jumin-shenfenzheng-haoma-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/zhongguo-jumin-shenfenzheng-haoma-with-specifications/test-vectors.json)
- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`zhongguo-jumin-shenfenzheng-haoma-c`](zhongguo-jumin-shenfenzheng-haoma-c/) | [README](zhongguo-jumin-shenfenzheng-haoma-c/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-c/spec/index.md) |
| C++ | [`zhongguo-jumin-shenfenzheng-haoma-cpp`](zhongguo-jumin-shenfenzheng-haoma-cpp/) | [README](zhongguo-jumin-shenfenzheng-haoma-cpp/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-cpp/spec/index.md) |
| C# | [`zhongguo-jumin-shenfenzheng-haoma-csharp`](zhongguo-jumin-shenfenzheng-haoma-csharp/) | [README](zhongguo-jumin-shenfenzheng-haoma-csharp/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-csharp/spec/index.md) |
| Elixir | [`zhongguo-jumin-shenfenzheng-haoma-elixir`](zhongguo-jumin-shenfenzheng-haoma-elixir/) | [README](zhongguo-jumin-shenfenzheng-haoma-elixir/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-elixir/spec/index.md) |
| Go | [`zhongguo-jumin-shenfenzheng-haoma-go`](zhongguo-jumin-shenfenzheng-haoma-go/) | [README](zhongguo-jumin-shenfenzheng-haoma-go/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-go/spec/index.md) |
| Java | [`zhongguo-jumin-shenfenzheng-haoma-java`](zhongguo-jumin-shenfenzheng-haoma-java/) | [README](zhongguo-jumin-shenfenzheng-haoma-java/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-java/spec/index.md) |
| JavaScript | [`zhongguo-jumin-shenfenzheng-haoma-javascript`](zhongguo-jumin-shenfenzheng-haoma-javascript/) | [README](zhongguo-jumin-shenfenzheng-haoma-javascript/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-javascript/spec/index.md) |
| Kotlin | [`zhongguo-jumin-shenfenzheng-haoma-kotlin`](zhongguo-jumin-shenfenzheng-haoma-kotlin/) | [README](zhongguo-jumin-shenfenzheng-haoma-kotlin/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-kotlin/spec/index.md) |
| PHP | [`zhongguo-jumin-shenfenzheng-haoma-php`](zhongguo-jumin-shenfenzheng-haoma-php/) | [README](zhongguo-jumin-shenfenzheng-haoma-php/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-php/spec/index.md) |
| Python | [`zhongguo-jumin-shenfenzheng-haoma-python`](zhongguo-jumin-shenfenzheng-haoma-python/) | [README](zhongguo-jumin-shenfenzheng-haoma-python/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-python/spec/index.md) |
| Ruby | [`zhongguo-jumin-shenfenzheng-haoma-ruby`](zhongguo-jumin-shenfenzheng-haoma-ruby/) | [README](zhongguo-jumin-shenfenzheng-haoma-ruby/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-ruby/spec/index.md) |
| Rust | [`zhongguo-jumin-shenfenzheng-haoma-rust`](zhongguo-jumin-shenfenzheng-haoma-rust/) | [README](zhongguo-jumin-shenfenzheng-haoma-rust/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-rust/spec/index.md) |
| Swift | [`zhongguo-jumin-shenfenzheng-haoma-swift`](zhongguo-jumin-shenfenzheng-haoma-swift/) | [README](zhongguo-jumin-shenfenzheng-haoma-swift/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-swift/spec/index.md) |
| TypeScript | [`zhongguo-jumin-shenfenzheng-haoma-typescript`](zhongguo-jumin-shenfenzheng-haoma-typescript/) | [README](zhongguo-jumin-shenfenzheng-haoma-typescript/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-typescript/spec/index.md) |
| Zig | [`zhongguo-jumin-shenfenzheng-haoma-zig`](zhongguo-jumin-shenfenzheng-haoma-zig/) | [README](zhongguo-jumin-shenfenzheng-haoma-zig/README.md) | [spec](zhongguo-jumin-shenfenzheng-haoma-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
