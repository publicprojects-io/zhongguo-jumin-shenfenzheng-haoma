package io.publicprojects.zhongguo_jumin_shenfenzheng_haoma

/**
 * A Resident Identity Card Number (China) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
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
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `zhongguo-jumin-shenfenzheng-haoma`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X") // null
 * ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X").value // "11010519491231002X"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class ZhongguoJuminShenfenzhengHaoma private constructor(val value: String) : Comparable<ZhongguoJuminShenfenzhengHaoma> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is ZhongguoJuminShenfenzhengHaoma && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: ZhongguoJuminShenfenzhengHaoma): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Resident Identity Card Number (China). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.DATE]: the embedded date of birth is not a real calendar date.
         * - [ErrorKind.CHECKSUM]: the check digit or check letter does not match the rest of the
         *   number, which usually means a typing mistake.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier as the validator reads it: separators removed (none; the value is taken
         * exactly as given); nothing else is touched.
         *
         * [validate] calls this first, and [ZhongguoJuminShenfenzhengHaoma] stores its result. It
         * never fails on a string: validation, not normalization, decides whether a value is
         * acceptable. Applying it twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): ZhongguoJuminShenfenzhengHaoma {
            validate(value)?.let { throw IdentifierException(it) }
            return ZhongguoJuminShenfenzhengHaoma(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): ZhongguoJuminShenfenzhengHaoma? = if (isValid(value)) ZhongguoJuminShenfenzhengHaoma(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Character set: all digits, except that the last character (the check) may be X, which
            // stands for the value 10. Lower-case x or any other character is Characters.
            val shape = s.isNotEmpty() &&
                (0 until s.length - 1).all { s[it] in '0'..'9' } &&
                (s[s.length - 1] in '0'..'9' || s[s.length - 1] == 'X')
            if (!shape) {
                return ErrorKind.CHARACTERS
            }
            // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
            if (s.length != 18) {
                return ErrorKind.LENGTH
            }
            // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
            // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
            // exactly; a date that does not exist is Date.
            if (!isCalendarDate(field(s.substring(6, 10)), field(s.substring(10, 12)), field(s.substring(12, 14)))) {
                return ErrorKind.DATE
            }
            // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
            // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
            val weights = intArrayOf(7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2)
            // The weighted sum modulo 11 selects the check character.
            val index = weightedSum(digitsOf(s.substring(0, 17)), weights) % 11
            // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
            // down to 2. The selected character must equal the 18th, else Checksum.
            return if ("10X98765432"[index] == s[17]) null else ErrorKind.CHECKSUM
        }

        private fun compactUnchecked(value: String): String {
            // The number has no separators to strip, so the value is used exactly as given.
            return value
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}

/** The decimal value of a short all-digit field (a day, a month, a year). */
private fun field(s: String): Int = minOf(number(s), Int.MAX_VALUE.toLong()).toInt()

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}

/** True when [year], [month] (1 to 12) and [day] name a real calendar day; the year is a full year. */
private fun isCalendarDate(year: Int, month: Int, day: Int): Boolean {
    val leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    val last = when (month) {
        1, 3, 5, 7, 8, 10, 12 -> 31
        4, 6, 9, 11 -> 30
        2 -> if (leap) 29 else 28
        else -> 0
    }
    return day in 1..last
}
