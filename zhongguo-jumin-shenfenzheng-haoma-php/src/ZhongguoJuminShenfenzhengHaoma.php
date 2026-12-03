<?php

declare(strict_types=1);

namespace PublicProjects\ZhongguoJuminShenfenzhengHaoma;

use JsonSerializable;
use Stringable;

/**
 * A Resident Identity Card Number (China) that has passed validate(), held in its compact form,
 * together with the static methods that validate one.
 *
 * 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) (中国 (Zhongguo)). Eighteen characters: a six-digit region, a
 * birth date YYYYMMDD, a three-digit sequence and a check (a digit or X) from weights 7 9 10 5 8 4
 * 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432 (ISO 7064 MOD 11-2).
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate zhongguo-jumin-shenfenzheng-haoma: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * ZhongguoJuminShenfenzhengHaoma::validate('11010519491231002X'); // null
 * ZhongguoJuminShenfenzhengHaoma::parse('11010519491231002X')->value(); // '11010519491231002X'
 * ```
 */
final class ZhongguoJuminShenfenzhengHaoma implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Resident Identity Card Number (China). The value is first reduced to its
     * compact() form; the rules then run in order and the first one broken is returned. The errors
     * this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     * - ErrorKind::Date: the embedded date of birth is not a real calendar date.
     * - ErrorKind::Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
     *
     * @param string $value the identifier as typed or stored, with or without separators
     * @return ErrorKind|null null when every rule passes, otherwise the first rule broken. A
     *     passing value is well formed; it is not proof that the identifier was issued.
     */
    public static function validate(string $value): ?ErrorKind
    {
        // Separators are removed first, then the identifier's own rules run on what remains.
        return self::validateCompact(self::compactUnchecked($value));
    }

    /**
     * True when validate() accepts the identifier.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function isValid(string $value): bool
    {
        return self::validate($value) === null;
    }

    /**
     * The identifier as the validator reads it: separators removed (none; the value is taken
     * exactly as given); nothing else is touched.
     *
     * validate() calls this first, and ZhongguoJuminShenfenzhengHaoma stores its result. It never fails on a string:
     * validation, not normalization, decides whether a value is acceptable. Applying it twice
     * gives the same result as applying it once.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function compact(string $value): string
    {
        return self::compactUnchecked($value);
    }

    /**
     * Validates the identifier and keeps its compact() form.
     *
     * @param string $value the identifier as typed or stored
     * @throws IdentifierException naming the first rule broken
     */
    public static function parse(string $value): self
    {
        $error = self::validate($value);
        if ($error !== null) {
            throw new IdentifierException($error);
        }
        return new self(self::compactUnchecked($value));
    }

    /**
     * Like parse(), but returns null instead of throwing for an invalid value.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function tryParse(string $value): ?self
    {
        return self::isValid($value) ? new self(self::compactUnchecked($value)) : null;
    }

    /**
     * The identifier in its compact() form.
     */
    public function value(): string
    {
        return $this->value;
    }

    /**
     * True when $other is a ZhongguoJuminShenfenzhengHaoma holding the same compact form.
     */
    public function equals(mixed $other): bool
    {
        return $other instanceof self && $other->value === $this->value;
    }

    /**
     * The compact() form, without separators.
     */
    public function __toString(): string
    {
        return $this->value;
    }

    /**
     * The compact() form, so json_encode() writes the identifier as a string.
     */
    public function jsonSerialize(): string
    {
        return $this->value;
    }

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static function validateCompact(string $s): ?ErrorKind
    {
        $n = strlen($s);
        // Character set: all digits, except that the last character (the check) may be X, which
        // stands for the value 10. Lower-case x or any other character is Characters.
        $shape = $n > 0
            && ($n === 1 || self::isDigits(substr($s, 0, $n - 1)))
            && (self::isDigits($s[$n - 1]) || $s[$n - 1] === 'X');
        if (!$shape) {
            return ErrorKind::Characters;
        }
        // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
        if ($n !== 18) {
            return ErrorKind::Length;
        }
        // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
        // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
        // exactly; a date that does not exist is Date.
        if (!self::isCalendarDate(self::field(substr($s, 6, 4)), self::field(substr($s, 10, 2)), self::field(substr($s, 12, 2)))) {
            return ErrorKind::Date;
        }
        // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
        // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
        $weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
        // The weighted sum modulo 11 selects the check character.
        $index = self::weightedSum(self::digitsOf(substr($s, 0, 17)), $weights) % 11;
        // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
        // down to 2. The selected character must equal the 18th, else Checksum.
        return '10X98765432'[$index] === $s[17] ? null : ErrorKind::Checksum;
    }

    private static function compactUnchecked(string $value): string
    {
        // The number has no separators to strip, so the value is used exactly as given.
        return $value;
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

    /**
     * True when $s is non-empty and every byte is an ASCII digit.
     */
    private static function isDigits(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if ($b < 0x30 || $b > 0x39) {
                return false;
            }
        }
        return true;
    }

    /**
     * The value of each byte of an all-digit string (any other byte wraps as Rust's u8 does).
     *
     * @return list<int>
     */
    private static function digitsOf(string $s): array
    {
        $digits = [];
        $n = strlen($s);
        for ($i = 0; $i < $n; $i++) {
            $digits[] = (ord($s[$i]) - 0x30) & 0xFF;
        }
        return $digits;
    }

    /**
     * The decimal value of an all-digit string; a value too large saturates.
     */
    private static function number(string $s): int
    {
        $n = 0;
        $len = strlen($s);
        for ($i = 0; $i < $len; $i++) {
            $d = (ord($s[$i]) - 0x30) & 0xFF;
            $n = $n > intdiv(PHP_INT_MAX - $d, 10) ? PHP_INT_MAX : $n * 10 + $d;
        }
        return $n;
    }

    /**
     * The decimal value of a short all-digit field (a day, a month, a year); saturates at the
     * largest 32-bit unsigned value, as Rust's u32 does.
     */
    private static function field(string $s): int
    {
        return min(self::number($s), 0xFFFFFFFF);
    }

    /**
     * The sum of each digit times its weight, over as many digits as there are weights.
     *
     * @param list<int> $digits
     * @param list<int> $weights
     */
    private static function weightedSum(array $digits, array $weights): int
    {
        $sum = 0;
        $n = min(count($digits), count($weights));
        for ($i = 0; $i < $n; $i++) {
            $sum += $digits[$i] * $weights[$i];
        }
        return $sum;
    }

    /**
     * True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
     */
    private static function isCalendarDate(int $year, int $month, int $day): bool
    {
        $leap = ($year % 4 === 0 && $year % 100 !== 0) || $year % 400 === 0;
        $last = match ($month) {
            1, 3, 5, 7, 8, 10, 12 => 31,
            4, 6, 9, 11 => 30,
            2 => $leap ? 29 : 28,
            default => 0,
        };
        return $day >= 1 && $day <= $last;
    }
}
