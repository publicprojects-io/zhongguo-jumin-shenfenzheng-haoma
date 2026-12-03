/**
 * # Resident Identity Card Number — China
 *
 * Validate the Resident Identity Card Number of China (居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ)).
 *
 * Eighteen characters under national standard GB 11643. The first six digits encode the region of
 * registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
 * number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is
 * a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
 * digits — a value of 10 is written as the letter X.
 *
 * **Where to find it:** Printed on the Resident Identity Card (居民身份证) and required for essentially
 * all administrative services in China, including medical insurance enrolment.
 *
 * | | |
 * |---|---|
 * | Country | China (中国 (Zhongguo)), ISO 3166 code `CN` |
 * | Identifier | Resident Identity Card Number |
 * | Native name | 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Eighteen characters under national standard GB 11643. The first six digits encode the region of
 * registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
 * number whose last digit's parity encodes sex (odd male, even female); the eighteenth character is
 * a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
 * digits — a value of 10 is written as the letter X.
 *
 * ## Validation rules
 *
 * Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
 * check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
 * 10X98765432 (ISO 7064 MOD 11-2).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, ZhongguoJuminShenfenzhengHaoma } from "@publicprojects/zhongguo-jumin-shenfenzheng-haoma-with-typescript";
 *
 * validate("11010519491231002X"); // { valid: true }
 * ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X").value; // "11010519491231002X"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `zhongguo-jumin-shenfenzheng-haoma`: same
 * rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 *
 * - `"Characters"`: reported for a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: reported for too few or too many characters once separators are removed.
 * - `"Checksum"`: reported for the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 * - `"Date"`: reported for the embedded date of birth is not a real calendar date.
 * - `"Structure"`: never reported by this identifier.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. Suitable for a log line or as the basis of a user-facing message; it never contains
 * any part of the input.
 *
 * @example
 * ```ts
 * ERROR_MESSAGES.Checksum; // "the check digit or check letter does not match"
 * ```
 */
export const ERROR_MESSAGES: Readonly<Record<ErrorKind, string>> = Object.freeze({
    Characters: "characters that cannot appear in this identifier",
    Length: "the wrong number of characters",
    Checksum: "the check digit or check letter does not match",
    Date: "an embedded date that is not a real calendar date",
    Structure: "a structural rule of the scheme is broken",
});

/**
 * The result of {@link validate}: valid, or invalid with the first rule broken.
 */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * Thrown by {@link ZhongguoJuminShenfenzhengHaoma.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     ZhongguoJuminShenfenzhengHaoma.parse("§1010519491231002X");
 * } catch (error) {
 *     if (error instanceof IdentifierError) error.kind; // "Characters"
 * }
 * ```
 */
export class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;

    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind) {
        super(ERROR_MESSAGES[kind]);
        this.name = "IdentifierError";
        this.kind = kind;
    }
}

/** The one valid result, shared because it carries no data. */
const VALID: ValidationResult = Object.freeze({ valid: true });

/**
 * A value that is not a string is a programming error, not invalid data, so it throws.
 *
 * @throws TypeError when `value` is not a string.
 */
function requireString(value: unknown, name: string): string {
    if (typeof value !== "string") {
        throw new TypeError(`${name}: expected a string, got ${typeof value}`);
    }
    return value;
}

/**
 * Validates a Resident Identity Card Number (China).
 *
 * Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
 * check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
 * 10X98765432 (ISO 7064 MOD 11-2).
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("11010519491231002X"); // { valid: true }
 * validate("§1010519491231002X"); // { valid: false, error: "Characters" }
 * ```
 */
export function validate(value: string): ValidationResult {
    // Separators are removed first, then the identifier's own rules run on what remains.
    const error = validateCompact(compactUnchecked(requireString(value, "validate")));
    return error === null ? VALID : Object.freeze({ valid: false, error });
}

/**
 * True when {@link validate} accepts the identifier. Use it where only a yes or no is needed,
 * such as filtering a list; use {@link validate} when the reason matters.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * isValid("11010519491231002X"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link ZhongguoJuminShenfenzhengHaoma} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("11010519491231002X"); // "11010519491231002X"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Resident Identity Card Number (China) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link ZhongguoJuminShenfenzhengHaoma.parse} and
 * {@link ZhongguoJuminShenfenzhengHaoma.tryParse}, and both validate first, so holding a `ZhongguoJuminShenfenzhengHaoma` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X");
 * id.value; // "11010519491231002X"
 * String(id); // "11010519491231002X"
 * JSON.stringify({ id }); // "{\"id\":\"11010519491231002X\"}"
 * ```
 */
export class ZhongguoJuminShenfenzhengHaoma {
    readonly #value: string;

    private constructor(value: string) {
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @param value - The identifier as typed or stored.
     * @returns The validated identifier.
     * @throws {@link IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X").value; // "11010519491231002X"
     * ```
     */
    static parse(value: string): ZhongguoJuminShenfenzhengHaoma {
        const normalized = compactUnchecked(requireString(value, "ZhongguoJuminShenfenzhengHaoma.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new ZhongguoJuminShenfenzhengHaoma(normalized);
    }

    /**
     * Like {@link ZhongguoJuminShenfenzhengHaoma.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * ZhongguoJuminShenfenzhengHaoma.tryParse("§1010519491231002X"); // undefined
     * ```
     */
    static tryParse(value: string): ZhongguoJuminShenfenzhengHaoma | undefined {
        const normalized = compactUnchecked(requireString(value, "ZhongguoJuminShenfenzhengHaoma.tryParse"));
        return validateCompact(normalized) === null ? new ZhongguoJuminShenfenzhengHaoma(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof ZhongguoJuminShenfenzhengHaoma && this.#value === other.#value;
    }

    /** The {@link compact} form, without separators. */
    toString(): string {
        return this.#value;
    }

    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string {
        return this.#value;
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or null when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

function validateCompact(s: string): ErrorKind | null {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    const last = s.slice(-1);
    const shape = s.length > 0 && /^[0-9]*$/.test(s.slice(0, -1)) && /^[0-9X]$/.test(last);
    if (!shape) return "Characters";
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.length !== 18) return "Length";
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s.slice(6, 10)), field(s.slice(10, 12)), field(s.slice(12, 14)))) {
        return "Date";
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    const weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    const index = weightedSum(digitsOf(s.slice(0, 17)), weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432".charAt(index) === last ? null : "Checksum";
}
function compactUnchecked(value: string): string {
    // The number has no separators to strip, so the value is used exactly as given.
    return value;
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no runtime dependencies.

/** The value of each character of an all-digit string. */
function digitsOf(s: string): number[] {
    return Array.from(s, (c) => c.charCodeAt(0) - 48);
}

/** The decimal value of an all-digit string (callers keep it under 16 digits); large input saturates at 2^64. */
function number(s: string): number {
    let n = 0;
    for (let i = 0; i < s.length; i++) n = Math.min(n * 10 + (s.charCodeAt(i) - 48), 2 ** 64);
    return n;
}

/** The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1. */
function field(s: string): number {
    return Math.min(number(s), 4294967295);
}

/** The sum of each digit times its weight, over as many digits as both lists have. */
function weightedSum(digits: readonly number[], weights: readonly number[]): number {
    let sum = 0;
    const n = Math.min(digits.length, weights.length);
    for (let i = 0; i < n; i++) sum += (digits[i] as number) * (weights[i] as number);
    return sum;
}

/** True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
function isCalendarDate(year: number, month: number, day: number): boolean {
    const leap = (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0;
    let last: number;
    if ([1, 3, 5, 7, 8, 10, 12].includes(month)) last = 31;
    else if ([4, 6, 9, 11].includes(month)) last = 30;
    else if (month === 2) last = leap ? 29 : 28;
    else return false;
    return day >= 1 && day <= last;
}
