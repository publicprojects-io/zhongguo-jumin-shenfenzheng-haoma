package io.publicprojects.zhongguo_jumin_shenfenzheng_haoma;

import java.util.Objects;
import java.util.Optional;

/**
 * A Resident Identity Card Number (China) that has passed validate, held in its compact form,
 * together with the static methods that validate one.
 *
 * <p>Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
 * check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
 * 10X98765432 (ISO 7064 MOD 11-2).
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X"); // Optional.empty
 * ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X").value(); // "11010519491231002X"
 * }</pre>
 */
public final class ZhongguoJuminShenfenzhengHaoma implements Comparable<ZhongguoJuminShenfenzhengHaoma> {
    private final String value;

    private ZhongguoJuminShenfenzhengHaoma(String value) {
        this.value = value;
    }

    /**
     * Validates a Resident Identity Card Number (China). The value is first reduced to
     * its {@link #compact(String)} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
     *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
     *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
     *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
     *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
     * </ul>
     *
     * @param value the identifier as typed or stored, with or without separators
     * @return empty when every rule passes, otherwise the first rule broken. A passing value is
     *     well formed; it is not proof that the identifier was issued.
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<ErrorKind> validate(String value) {
        Objects.requireNonNull(value, "value");
        // Separators are removed first, then the identifier's own rules run on what remains.
        return Optional.ofNullable(validateCompact(compactUnchecked(value)));
    }

    /**
     * True when {@link #validate(String)} accepts the identifier.
     *
     * @param value the identifier as typed or stored
     * @return whether the identifier is well formed
     * @throws NullPointerException if {@code value} is null
     */
    public static boolean isValid(String value) {
        return validate(value).isEmpty();
    }

    /**
     * The identifier as the validator reads it: separators removed (none; the value is taken
     * exactly as given); nothing else is touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link ZhongguoJuminShenfenzhengHaoma} stores its result. It
     * never fails on a string: validation, not normalization, decides whether a value is
     * acceptable. Applying it twice gives the same result as applying it once.
     *
     * @param value the identifier as typed or stored
     * @return the compact form
     * @throws NullPointerException if {@code value} is null
     */
    public static String compact(String value) {
        Objects.requireNonNull(value, "value");
        return compactUnchecked(value);
    }

    /**
     * Validates the identifier and keeps its {@link #compact(String)} form.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier
     * @throws IdentifierException naming the first rule broken
     * @throws NullPointerException if {@code value} is null
     */
    public static ZhongguoJuminShenfenzhengHaoma parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new ZhongguoJuminShenfenzhengHaoma(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<ZhongguoJuminShenfenzhengHaoma> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new ZhongguoJuminShenfenzhengHaoma(normalized)) : Optional.empty();
    }

    /**
     * The identifier in its {@link #compact(String)} form.
     *
     * @return the compact form
     */
    public String value() {
        return value;
    }

    /** True when both hold the same compact form. */
    @Override
    public boolean equals(Object other) {
        return other instanceof ZhongguoJuminShenfenzhengHaoma that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(ZhongguoJuminShenfenzhengHaoma other) {
        return value.compareTo(other.value);
    }

    /** The {@link #compact(String)} form, without separators. */
    @Override
    public String toString() {
        return value;
    }

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static ErrorKind validateCompact(String s) {
        // Character set: all digits, except that the last character (the check) may be X, which
        // stands for the value 10. Lower-case x or any other character is Characters.
        boolean shape = !s.isEmpty();
        for (int i = 0; shape && i < s.length() - 1; i++) {
            char c = s.charAt(i);
            shape = c >= '0' && c <= '9';
        }
        if (shape) {
            char c = s.charAt(s.length() - 1);
            shape = (c >= '0' && c <= '9') || c == 'X';
        }
        if (!shape) {
            return ErrorKind.CHARACTERS;
        }
        // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
        if (s.length() != 18) {
            return ErrorKind.LENGTH;
        }
        // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
        // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
        // exactly; a date that does not exist is Date.
        if (!isCalendarDate(field(s.substring(6, 10)), field(s.substring(10, 12)), field(s.substring(12, 14)))) {
            return ErrorKind.DATE;
        }
        // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
        // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
        int[] weights = {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2};
        // The weighted sum modulo 11 selects the check character.
        int index = weightedSum(digitsOf(s.substring(0, 17)), weights) % 11;
        // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
        // down to 2. The selected character must equal the 18th, else Checksum.
        return "10X98765432".charAt(index) == s.charAt(17) ? null : ErrorKind.CHECKSUM;
    }
    private static String compactUnchecked(String value) {
        // The number has no separators to strip, so the value is used exactly as given.
        return value;
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

    /** The value of each character of an all-digit string. */
    private static int[] digitsOf(String s) {
        int[] digits = new int[s.length()];
        for (int i = 0; i < s.length(); i++) {
            digits[i] = s.charAt(i) - '0';
        }
        return digits;
    }

    /** The decimal value of an all-digit string; a value too large for a long saturates. */
    private static long number(String s) {
        long n = 0;
        for (int i = 0; i < s.length(); i++) {
            int d = (s.charAt(i) - '0') & 0xFFFF;
            n = n > (Long.MAX_VALUE - d) / 10 ? Long.MAX_VALUE : n * 10 + d;
        }
        return n;
    }

    /** The decimal value of a short all-digit field (a day, a month, a year). */
    private static int field(String s) {
        return (int) Math.min(number(s), Integer.MAX_VALUE);
    }

    /** The sum of each digit times its weight, over as many digits as both lists have. */
    private static int weightedSum(int[] digits, int[] weights) {
        int sum = 0;
        int n = Math.min(digits.length, weights.length);
        for (int i = 0; i < n; i++) {
            sum += digits[i] * weights[i];
        }
        return sum;
    }

    /** True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
    private static boolean isCalendarDate(int year, int month, int day) {
        boolean leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
        int last = switch (month) {
            case 1, 3, 5, 7, 8, 10, 12 -> 31;
            case 4, 6, 9, 11 -> 30;
            case 2 -> leap ? 29 : 28;
            default -> 0;
        };
        return day >= 1 && day <= last;
    }
}
