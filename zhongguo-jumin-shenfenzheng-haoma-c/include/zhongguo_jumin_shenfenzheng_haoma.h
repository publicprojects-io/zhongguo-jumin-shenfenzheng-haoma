/**
 * @file zhongguo_jumin_shenfenzheng_haoma.h
 * @brief Validate the Resident Identity Card Number of China (居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ)).
 *
 * Eighteen characters under national standard GB 11643. The first six digits encode the region of
 * registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
 * number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is
 * a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
 * digits — a value of 10 is written as the letter X.
 *
 * Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
 * check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
 * 10X98765432 (ISO 7064 MOD 11-2).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS: a character outside the identifier's alphabet,
 *   such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH: too few or too many characters once separators are
 *   removed.
 * - ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE: the embedded date of birth is not a real calendar date.
 * - ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM: the check digit or check letter does not match the
 *   rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate zhongguo-jumin-shenfenzheng-haoma: same rules, same
 * error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_H
#define ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with zhongguo_jumin_shenfenzheng_haoma_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum zhongguo_jumin_shenfenzheng_haoma_result {
    /** Every rule passes: the value is well formed. */
    ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_STRUCTURE = 5,
} zhongguo_jumin_shenfenzheng_haoma_result;

/**
 * The size of zhongguo_jumin_shenfenzheng_haoma_value::compact: longer than the compact form of any
 * valid value.
 */
#define ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_VALUE_CAPACITY 64

/**
 * A Resident Identity Card Number (China) that has passed
 * zhongguo_jumin_shenfenzheng_haoma_validate(), held in its compact form. Make one with
 * zhongguo_jumin_shenfenzheng_haoma_parse(); two spellings of one identifier give equal compact
 * strings (compare them with strcmp).
 */
typedef struct zhongguo_jumin_shenfenzheng_haoma_value {
    /** The compact form, NUL-terminated. */
    char compact[ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_VALUE_CAPACITY];
} zhongguo_jumin_shenfenzheng_haoma_value;

/**
 * Validates a Resident Identity Card Number (China). The value is first reduced to its compact form
 * (see zhongguo_jumin_shenfenzheng_haoma_compact()); the rules then run in order and the first one
 * broken is returned. A passing value is well formed; it is not proof that the identifier was
 * issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS.
 * @return ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK when every rule passes, otherwise the kind of the
 *     first rule broken.
 */
zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_validate(const char *value);

/**
 * True when zhongguo_jumin_shenfenzheng_haoma_validate() returns
 * ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool zhongguo_jumin_shenfenzheng_haoma_is_valid(const char *value);

/**
 * As zhongguo_jumin_shenfenzheng_haoma_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS.
 * @param length The number of bytes.
 */
zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_validate_n(const char *value, size_t length);

/**
 * True when zhongguo_jumin_shenfenzheng_haoma_validate_n() returns
 * ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool zhongguo_jumin_shenfenzheng_haoma_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier as the validator reads it:
 * separators removed (none; the value is taken exactly as given); nothing else is touched. It never
 * fails: validation, not normalization, decides whether a value is acceptable. Applying it twice
 * gives the same result as applying it once.
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t zhongguo_jumin_shenfenzheng_haoma_compact(const char *value, char *out, size_t out_size);

/**
 * As zhongguo_jumin_shenfenzheng_haoma_compact(), for a string given by its bytes and length rather
 * than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t zhongguo_jumin_shenfenzheng_haoma_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as zhongguo_jumin_shenfenzheng_haoma_validate() does and, when it is valid,
 * keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS).
 * @param out   Receives the compact form when the result is ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK,
 *              and the empty string
 *              otherwise; NULL is rejected as ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_CHARACTERS.
 * @return The same result as zhongguo_jumin_shenfenzheng_haoma_validate().
 */
zhongguo_jumin_shenfenzheng_haoma_result zhongguo_jumin_shenfenzheng_haoma_parse(const char *value, zhongguo_jumin_shenfenzheng_haoma_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_OK). It never contains any
 * part of the input.
 *
 * @param result A zhongguo_jumin_shenfenzheng_haoma_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *zhongguo_jumin_shenfenzheng_haoma_describe(zhongguo_jumin_shenfenzheng_haoma_result result);

#ifdef __cplusplus
}
#endif

#endif /* ZHONGGUO_JUMIN_SHENFENZHENG_HAOMA_H */
