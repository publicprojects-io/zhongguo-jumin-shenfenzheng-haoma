---
title: "Test vectors: Resident Identity Card Number (China)"
identifier: zhongguo-jumin-shenfenzheng-haoma
version: 0.1.0
status: accepted
---

# Test vectors: Resident Identity Card Number (China)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `11010519491231002X` | `Ok` | `11010519491231002X` |
| <a id="tv-2"></a>TV-2 | `11010519491331002X` | `Date` | `11010519491331002X` |
| <a id="tv-3"></a>TV-3 | `11010519491231002` | `Length` | `11010519491231002` |
| <a id="tv-4"></a>TV-4 | `01010519491231002X` | `Checksum` | `01010519491231002X` |
| <a id="tv-5"></a>TV-5 | `110105200002290021` | `Ok` | `110105200002290021` |
| <a id="tv-6"></a>TV-6 | `11010519000229002X` | `Date` | `11010519000229002X` |
| <a id="tv-7"></a>TV-7 | `11010519491231002x` | `Characters` | `11010519491231002x` |
| <a id="tv-8"></a>TV-8 | `110105491231002` | `Length` | `110105491231002` |
| <a id="tv-9"></a>TV-9 | `§1010519491231002X` | `Characters` | `§1010519491231002X` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `11010519491231002X` | `11010519491231002X` |
