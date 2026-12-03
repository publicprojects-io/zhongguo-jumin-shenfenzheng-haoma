/*
 * zhongguo_jumin_shenfenzheng_haoma.c: the Resident Identity Card Number (China) validator.
 *
 * The C twin of the Rust crate zhongguo-jumin-shenfenzheng-haoma; the public API is documented in
 * include/zhongguo_jumin_shenfenzheng_haoma.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * zhongguo_jumin_shenfenzheng_haoma_ functions declared in the header.
 */
#include "zhongguo_jumin_shenfenzheng_haoma.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* The size of the stack buffer validation compacts into. A longer compact form (far longer
 * than any identifier) is built on the heap, so that the answer is the Rust crate's for every
 * input, however long. */
#define COMPACT_STACK_BUFFER 256

/* ---------------------------------------------------------------------------------------------
 * Private helpers. Each identifier library carries its own copy of the helpers it uses, so the
 * libraries share no code and have no dependencies. */

/* Writes byte c at position at of a compact form being built in out (out_size bytes), when it
 * fits with room left for the terminating NUL; otherwise does nothing. Every compact function
 * writes through emit, so a short buffer is never overrun, and returns the full length. */
static void emit(char *out, size_t out_size, size_t at, char c) {
    if (out != NULL && at + 1 < out_size) {
        out[at] = c;
    }
}

/* True when byte c is an ASCII digit. */
static bool is_digit(char c) {
    return c >= '0' && c <= '9';
}

/* The value of each byte of an all-digit string s (n bytes), written to d (n entries). */
static void digits_of(const char *s, size_t n, uint32_t *d) {
    for (size_t i = 0; i < n; i++) {
        d[i] = (uint32_t)(unsigned char)((unsigned char)s[i] - '0');
    }
}

/* The decimal value of an all-digit string s (n bytes); long input saturates. */
static uint64_t number(const char *s, size_t n) {
    uint64_t value = 0;
    for (size_t i = 0; i < n; i++) {
        uint64_t d = (uint64_t)(unsigned char)((unsigned char)s[i] - '0');
        if (value > (UINT64_MAX - d) / 10) {
            value = UINT64_MAX;
        } else {
            value = value * 10 + d;
        }
    }
    return value;
}

/* The decimal value of a short all-digit field (a day, a month, a year); saturates at
 * UINT32_MAX. */
static uint32_t field(const char *s, size_t n) {
    uint64_t value = number(s, n);
    return value > UINT32_MAX ? UINT32_MAX : (uint32_t)value;
}

/* The sum of each digit times its weight, over as many digits as both arrays have (nd digits,
 * nw weights). Unsigned 32-bit arithmetic, as Rust's u32. */
static uint32_t weighted_sum(const uint32_t *d, size_t nd, const uint32_t *w, size_t nw) {
    uint32_t sum = 0;
    for (size_t i = 0; i < nd && i < nw; i++) {
        sum += d[i] * w[i];
    }
    return sum;
}

/* True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
static bool is_calendar_date(uint32_t year, uint32_t month, uint32_t day) {
    bool leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    uint32_t last;
    switch (month) {
    case 1: case 3: case 5: case 7: case 8: case 10: case 12:
        last = 31;
        break;
    case 4: case 6: case 9: case 11:
        last = 30;
        break;
    case 2:
        last = leap ? 29 : 28;
        break;
    default:
        return false;
    }
    return day >= 1 && day <= last;
}

/* ---------------------------------------------------------------------------------------------
 * The compact form, built into a caller's buffer. */

static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size);

/* The compact form of value (length bytes) as a NUL-terminated string of *len bytes: in buf
 * (buf_size bytes) when it fits, otherwise in a new heap block that the caller frees. NULL only
 * when that heap allocation fails. */
static char *compact_view(const char *value, size_t length, char *buf, size_t buf_size, size_t *len) {
    size_t n = compact_unchecked(value, length, buf, buf_size);
    *len = n;
    if (n < buf_size) {
        buf[n] = '\0';
        return buf;
    }
    char *heap = malloc(n + 1);
    if (heap == NULL) {
        return NULL;
    }
    (void)compact_unchecked(value, length, heap, n + 1);
    heap[n] = '\0';
    return heap;
}

/* ---------------------------------------------------------------------------------------------
 * The validator. It receives the compact form (s, n bytes; s[n] is NUL) and applies the
 * scheme's rules in order, returning the first rule broken, or ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK
 * when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static zhongguo_jumin_shenfenzheng_haoma_result validate_compact(const char *s, size_t n) {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    bool shape = n > 0;
    for (size_t i = 0; shape && i + 1 < n; i++) {
        shape = is_digit(s[i]);
    }
    shape = shape && (is_digit(s[n - 1]) || s[n - 1] == 'X');
    if (!shape) {
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (n != 18) {
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!is_calendar_date(field(s + 6, 4), field(s + 10, 2), field(s + 12, 2))) {
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    static const uint32_t weights[17] = {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2};
    // The weighted sum modulo 11 selects the check character.
    uint32_t d[17];
    digits_of(s, 17, d);
    uint32_t index = weighted_sum(d, 17, weights, 17) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432"[index] == s[17] ? ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK : ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // The number has no separators to strip, so the value is used exactly as given.
    for (size_t i = 0; i < length; i++) {
        emit(out, out_size, i, value[i]);
    }
    return length;
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_validate(const char *value) {
    if (value == NULL) {
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS;
    }
    return zhongguo_jumin_shenfenzheng_haoma_validate_n(value, strlen(value));
}

zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH;
    }
    zhongguo_jumin_shenfenzheng_haoma_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool zhongguo_jumin_shenfenzheng_haoma_is_valid(const char *value) {
    return zhongguo_jumin_shenfenzheng_haoma_validate(value) == ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK;
}

bool zhongguo_jumin_shenfenzheng_haoma_is_valid_n(const char *value, size_t length) {
    return zhongguo_jumin_shenfenzheng_haoma_validate_n(value, length) == ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK;
}

size_t zhongguo_jumin_shenfenzheng_haoma_compact(const char *value, char *out, size_t out_size) {
    return zhongguo_jumin_shenfenzheng_haoma_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t zhongguo_jumin_shenfenzheng_haoma_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_parse(const char *value, zhongguo_jumin_shenfenzheng_haoma_value *out) {
    if (out == NULL) {
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS;
    }
    out->compact[0] = '\0';
    zhongguo_jumin_shenfenzheng_haoma_result result = zhongguo_jumin_shenfenzheng_haoma_validate(value);
    if (result != ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK) {
        return result;
    }
    if (zhongguo_jumin_shenfenzheng_haoma_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH;
    }
    return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK;
}

const char *zhongguo_jumin_shenfenzheng_haoma_describe(zhongguo_jumin_shenfenzheng_haoma_result result) {
    switch (result) {
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK:
        return "valid";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH:
        return "the wrong number of characters";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM:
        return "the check digit or check letter does not match";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE:
        return "an embedded date that is not a real calendar date";
    case ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
