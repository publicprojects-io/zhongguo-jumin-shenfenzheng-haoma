import Foundation
import XCTest
import PublicProjectsZhongguoJuminShenfenzhengHaoma

final class ZhongguoJuminShenfenzhengHaomaTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("11010519491231002X", nil),
        ("11010519491331002X", .date),
        ("11010519491231002", .length),
        ("01010519491231002X", .checksum),
        ("110105200002290021", nil),
        ("11010519000229002X", .date),
        ("11010519491231002x", .characters),
        ("110105491231002", .length),
        ("§1010519491231002X", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(ZhongguoJuminShenfenzhengHaoma.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("11010519491231002X", nil)
        XCTAssertTrue(ZhongguoJuminShenfenzhengHaoma.isValid("11010519491231002X"))
        let id = try ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X")
        sameBytes(id.value, ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X"))
        sameBytes(id.value, "11010519491231002X")
        sameBytes(id.description, id.value)
        XCTAssertEqual(ZhongguoJuminShenfenzhengHaoma("11010519491231002X"), id)
        XCTAssertEqual(ZhongguoJuminShenfenzhengHaoma(id.description), id)
        XCTAssertEqual(try ZhongguoJuminShenfenzhengHaoma.parse(ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try ZhongguoJuminShenfenzhengHaoma.parse(ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"11010519491231002X\"]")
        XCTAssertEqual(try JSONDecoder().decode([ZhongguoJuminShenfenzhengHaoma].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([ZhongguoJuminShenfenzhengHaoma].self, from: Data("[\"§1010519491231002X\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(ZhongguoJuminShenfenzhengHaoma.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(ZhongguoJuminShenfenzhengHaoma(value) == nil, want != nil)
            do {
                let id = try ZhongguoJuminShenfenzhengHaoma.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, ZhongguoJuminShenfenzhengHaoma.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = ZhongguoJuminShenfenzhengHaoma.compact(value)
            sameBytes(ZhongguoJuminShenfenzhengHaoma.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("11010519491231002X".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = ZhongguoJuminShenfenzhengHaoma.validate(value)
                _ = ZhongguoJuminShenfenzhengHaoma.compact(value)
                _ = ZhongguoJuminShenfenzhengHaoma(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = ZhongguoJuminShenfenzhengHaoma.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = ZhongguoJuminShenfenzhengHaoma.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = ZhongguoJuminShenfenzhengHaoma.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("01010519491231002X", .checksum)
    }

    func testChecksCheckXAndLeapYears() {
        expect("11010519491231002X", nil)
        expect("110105200002290021", nil)
        expect("11010519000229002X", .date)
        expect("11010519491231002x", .characters)
        expect("110105491231002", .length)
    }
}
