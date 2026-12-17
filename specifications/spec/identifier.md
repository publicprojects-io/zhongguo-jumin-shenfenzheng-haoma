---
title: "Identifier: Resident Identity Card Number (China)"
identifier: zhongguo-jumin-shenfenzheng-haoma
version: 0.1.0
status: accepted
---

# Identifier: Resident Identity Card Number (China)

| | |
|---|---|
| Country | China |
| Country (native) | 中国 (Zhongguo) |
| ISO 3166 code | `CN` |
| Identifier | Resident Identity Card Number |
| Native name | 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

## Description

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Where it is found

Printed on the Resident Identity Card (居民身份证) and required for essentially all administrative services in China, including medical insurance enrolment.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
- Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`zhongguo-jumin-shenfenzheng-haoma`](https://github.com/publicprojects-io/zhongguo-jumin-shenfenzheng-haoma/tree/main/implementations/rust).
