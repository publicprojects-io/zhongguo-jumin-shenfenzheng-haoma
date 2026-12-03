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
 * ```js
 * import { validate, ZhongguoJuminShenfenzhengHaoma } from "@publicprojects/zhongguo-jumin-shenfenzheng-haoma-with-javascript";
 *
 * validate("11010519491231002X"); // { valid: true }
 * ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X").value; // "11010519491231002X"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `zhongguo-jumin-shenfenzheng-haoma`: same
 * rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {@link validate}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {
    readonly Characters: "characters that cannot appear in this identifier";
    readonly Length: "the wrong number of characters";
    readonly Checksum: "the check digit or check letter does not match";
    readonly Date: "an embedded date that is not a real calendar date";
    readonly Structure: "a structural rule of the scheme is broken";
};

/**
 * Thrown by {@link ZhongguoJuminShenfenzhengHaoma.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}

/**
 * Validates a Resident Identity Card Number (China): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("11010519491231002X"); // { valid: true }
 * validate("§1010519491231002X"); // { valid: false, error: "Characters" }
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {@link validate} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
 * The identifier as the validator reads it: separators removed (none; the value is taken exactly as
 * given); nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("11010519491231002X"); // "11010519491231002X"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Resident Identity Card Number (China) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link ZhongguoJuminShenfenzhengHaoma.parse} or {@link ZhongguoJuminShenfenzhengHaoma.tryParse}.
 */
export declare class ZhongguoJuminShenfenzhengHaoma {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): ZhongguoJuminShenfenzhengHaoma;
    /**
     * Like {@link ZhongguoJuminShenfenzhengHaoma.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): ZhongguoJuminShenfenzhengHaoma | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
