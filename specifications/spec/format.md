---
title: "Format: Resident Identity Card Number (China)"
identifier: zhongguo-jumin-shenfenzheng-haoma
version: 0.1.0
status: accepted
---

# Format: Resident Identity Card Number (China)

## Written format

Eighteen characters under national standard GB 11643. The first six digits encode the region of registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a value of 10 is written as the letter X.

## Rules in brief

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.

This identifier has its own normalization; it is defined step by step in [algorithm.md](algorithm.md#custom-normalization).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `11010519491231002X` | `11010519491231002X` |

## Example

`11010519491231002X` is valid; its compact form is `11010519491231002X`.
