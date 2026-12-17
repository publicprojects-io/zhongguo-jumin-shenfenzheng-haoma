import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, ZhongguoJuminShenfenzhengHaoma } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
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

describe("@publicprojects/zhongguo-jumin-shenfenzheng-haoma-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("11010519491231002X"), { valid: true });
        assert.equal(isValid("11010519491231002X"), true);
        const id = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X");
        assert.equal(id.value, compact("11010519491231002X"));
        assert.equal(id.value, "11010519491231002X");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(ZhongguoJuminShenfenzhengHaoma.tryParse("11010519491231002X")?.equals(id), true);
        assert.equal(ZhongguoJuminShenfenzhengHaoma.parse(compact("11010519491231002X")).equals(id), true);
        assert.equal(id.equals(null), false);
        assert.equal(id.equals(undefined), false);
        assert.equal(id.equals(id.value), false);
        assert.equal(id.equals({}), false);
    });

    for (const [value, expected] of WORKED) {
        test(`worked example ${JSON.stringify(value)}`, () => {
            assert.deepEqual(validate(value), expected);
            assert.equal(isValid(value), expected.valid);
            if (expected.valid) {
                assert.equal(ZhongguoJuminShenfenzhengHaoma.parse(value).value, compact(value));
            } else {
                assert.throws(() => ZhongguoJuminShenfenzhengHaoma.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(ZhongguoJuminShenfenzhengHaoma.tryParse(value), undefined);
            }
        });
    }

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            assert.equal(compact(once), once);
            assert.deepEqual(validate(once), validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."11010519491231002X"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                assert.doesNotThrow(() => validate(chars.join("")));
                assert.doesNotThrow(() => compact(chars.join("")));
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ", "𝟘"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                assert.doesNotThrow(() => validate(chars.join("")));
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                assert.doesNotThrow(() => validate(c.repeat(n)));
            }
        }
        // A lone surrogate is a JavaScript string too.
        assert.doesNotThrow(() => validate("\ud800" + "11010519491231002X"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§1010519491231002X"), { valid: false, error: "Characters" });
        assert.throws(() => ZhongguoJuminShenfenzhengHaoma.parse("§1010519491231002X"), IdentifierError);
        try {
            ZhongguoJuminShenfenzhengHaoma.parse("§1010519491231002X");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(ZhongguoJuminShenfenzhengHaoma.tryParse("§1010519491231002X"), undefined);
        assert.equal(ERROR_MESSAGES.Checksum, "the check digit or check letter does not match");
        assert.equal(Object.isFrozen(ERROR_MESSAGES), true);
    });

    test("a value that is not a string is a programming error", () => {
        // @ts-expect-error: a number is not a string.
        assert.throws(() => validate(42), { name: "TypeError", message: /^validate:/ });
        // @ts-expect-error: a number is not a string.
        assert.throws(() => isValid(42), { name: "TypeError", message: /^isValid:/ });
        // @ts-expect-error: null is not a string.
        assert.throws(() => compact(null), { name: "TypeError", message: /^compact:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => ZhongguoJuminShenfenzhengHaoma.parse(undefined), { name: "TypeError", message: /^ZhongguoJuminShenfenzhengHaoma\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => ZhongguoJuminShenfenzhengHaoma.tryParse(undefined), { name: "TypeError", message: /^ZhongguoJuminShenfenzhengHaoma\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new ZhongguoJuminShenfenzhengHaoma(Symbol("ZhongguoJuminShenfenzhengHaoma"), "11010519491231002X"), TypeError);
    });
});

describe("@publicprojects/zhongguo-jumin-shenfenzheng-haoma-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("01010519491231002X"), { valid: false, error: "Checksum" });
    });

    test("checks check x and leap years", () => {
        assert.deepEqual(validate("11010519491231002X"), { valid: true });
        assert.deepEqual(validate("110105200002290021"), { valid: true });
        assert.deepEqual(validate("11010519000229002X"), { valid: false, error: "Date" });
        assert.deepEqual(validate("11010519491231002x"), { valid: false, error: "Characters" });
        assert.deepEqual(validate("110105491231002"), { valid: false, error: "Length" });
    });
});
