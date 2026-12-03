import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, ZhongguoJuminShenfenzhengHaoma, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["11010519491231002X", { valid: true }],
    ["11010519491331002X", { valid: false, error: "Date" }],
    ["11010519491231002", { valid: false, error: "Length" }],
    ["01010519491231002X", { valid: false, error: "Checksum" }],
    ["110105200002290021", { valid: true }],
    ["11010519000229002X", { valid: false, error: "Date" }],
    ["11010519491231002x", { valid: false, error: "Characters" }],
    ["110105491231002", { valid: false, error: "Length" }],
    ["§1010519491231002X", { valid: false, error: "Characters" }],
];

describe("@publicprojects/zhongguo-jumin-shenfenzheng-haoma-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("11010519491231002X")).toEqual({ valid: true });
        expect(isValid("11010519491231002X")).toBe(true);
        const id = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X");
        expect(id.value).toBe(compact("11010519491231002X"));
        expect(id.value).toBe("11010519491231002X");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(ZhongguoJuminShenfenzhengHaoma.tryParse("11010519491231002X")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(ZhongguoJuminShenfenzhengHaoma.parse(compact("11010519491231002X")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(ZhongguoJuminShenfenzhengHaoma.parse(value).value).toBe(compact(value));
        } else {
            expect(() => ZhongguoJuminShenfenzhengHaoma.parse(value)).toThrow(IdentifierError);
            try {
                ZhongguoJuminShenfenzhengHaoma.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(ZhongguoJuminShenfenzhengHaoma.tryParse(value)).toBeUndefined();
        }
    });

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."11010519491231002X"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                expect(() => validate(c.repeat(n))).not.toThrow();
            }
        }
        expect(() => validate("\ud800" + "11010519491231002X")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§1010519491231002X");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => ZhongguoJuminShenfenzhengHaoma.parse("§1010519491231002X")).toThrow(IdentifierError);
        try {
            ZhongguoJuminShenfenzhengHaoma.parse("§1010519491231002X");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(ZhongguoJuminShenfenzhengHaoma.tryParse("§1010519491231002X")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => ZhongguoJuminShenfenzhengHaoma.parse(undefined as unknown as string)).toThrow(/^ZhongguoJuminShenfenzhengHaoma\.parse:/);
        expect(() => ZhongguoJuminShenfenzhengHaoma.tryParse(undefined as unknown as string)).toThrow(/^ZhongguoJuminShenfenzhengHaoma\.tryParse:/);
    });
});

describe("@publicprojects/zhongguo-jumin-shenfenzheng-haoma-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("01010519491231002X")).toEqual({ valid: false, error: "Checksum" });
    });

    test("checks check x and leap years", () => {
        expect(validate("11010519491231002X")).toEqual({ valid: true });
        expect(validate("110105200002290021")).toEqual({ valid: true });
        expect(validate("11010519000229002X")).toEqual({ valid: false, error: "Date" });
        expect(validate("11010519491231002x")).toEqual({ valid: false, error: "Characters" });
        expect(validate("110105491231002")).toEqual({ valid: false, error: "Length" });
    });
});
