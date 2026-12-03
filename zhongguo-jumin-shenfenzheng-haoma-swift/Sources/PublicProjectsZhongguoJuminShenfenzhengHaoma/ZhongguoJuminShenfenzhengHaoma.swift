// ZhongguoJuminShenfenzhengHaoma: the Resident Identity Card Number of China (居民身份证号码 (Jūmín
// Shēnfènzhèng Hàomǎ)).
//
// This module is the Swift twin of the Rust crate zhongguo-jumin-shenfenzheng-haoma: same rules,
// same error kinds, same worked examples. The contract is in spec/index.md.

/// Why an identifier failed validation: which rule it broke.
///
/// Its ``description`` never contains any part of the input, so it is safe to log. The kinds are
/// the same in every identifier package of this family, and match the Rust crates' `Error`
/// variants; ``rawValue`` is the variant's name, such as `"Checksum"`.
public enum ErrorKind: String, Error, CaseIterable, Sendable, CustomStringConvertible {
    /// Characters that cannot appear in this identifier. For this identifier: a character outside
    /// the identifier's alphabet, such as a letter where only digits belong, a lower-case letter,
    /// or a symbol.
    case characters = "Characters"

    /// The wrong number of characters. For this identifier: too few or too many characters once
    /// separators are removed.
    case length = "Length"

    /// The check digit or check letter does not match. For this identifier: the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    case checksum = "Checksum"

    /// An embedded date of birth that is not a real calendar date. For this identifier: the
    /// embedded date of birth is not a real calendar date.
    case date = "Date"

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). Never reported by this identifier; it exists so that every identifier package has
    /// the same error kinds.
    case structure = "Structure"

    /// A short lower-case description of the rule, the same text as the Rust crate's `Display`.
    /// It never contains any part of the input.
    public var description: String {
        switch self {
        case .characters:
            return "characters that cannot appear in this identifier"
        case .length:
            return "the wrong number of characters"
        case .checksum:
            return "the check digit or check letter does not match"
        case .date:
            return "an embedded date that is not a real calendar date"
        case .structure:
            return "a structural rule of the scheme is broken"
        }
    }
}

/// A Resident Identity Card Number (China) that has passed validation, held in its compact form.
///
/// Eighteen characters under national standard GB 11643. The first six digits encode the region of
/// registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
/// number whose last digit's parity encodes sex (odd male, even female); the eighteenth character
/// is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
/// digits — a value of 10 is written as the letter X.
///
/// Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
/// check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
/// 10X98765432 (ISO 7064 MOD 11-2).
///
/// The rules are tried in order and the first one broken is reported:
///
/// - ``ErrorKind/characters``: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - ``ErrorKind/length``: too few or too many characters once separators are removed.
/// - ``ErrorKind/date``: the embedded date of birth is not a real calendar date.
/// - ``ErrorKind/checksum``: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
/// that passes is well formed; it does not prove that the identifier was issued.
///
/// Make one with ``parse(_:)`` (which throws the ``ErrorKind``) or ``init(_:)`` (which returns
/// `nil`); two spellings of one identifier give equal values. Equality, hashing and ordering
/// compare the UTF-8 bytes of the compact form. Encoded, it is a single string; decoding
/// validates it.
///
/// ```swift
/// ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X") // nil
/// ZhongguoJuminShenfenzhengHaoma.validate("§1010519491231002X") // .characters
/// ```
public struct ZhongguoJuminShenfenzhengHaoma: Hashable, Comparable, Sendable, CustomStringConvertible, LosslessStringConvertible, Codable {
    /// The compact form of the identifier, without separators.
    public let value: String

    private init(compact: [UInt8]) {
        value = String(decoding: compact, as: UTF8.self)
    }

    /// Validates a Resident Identity Card Number (China).
    ///
    /// The value is first reduced to its ``compact(_:)`` form; the rules then run in order and
    /// the first one broken is returned. A passing value is well formed; it is not proof that the
    /// identifier was issued.
    ///
    /// - Parameter value: The identifier as typed, with or without separators.
    /// - Returns: `nil` when every rule passes, otherwise the ``ErrorKind`` of the first rule
    ///   broken.
    public static func validate(_ value: String) -> ErrorKind? {
        // Separators are removed first, then the identifier's own rules run on what remains.
        validateCompact(compactUnchecked(Array(value.utf8)))
    }

    /// Whether ``validate(_:)`` accepts the identifier.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: `true` exactly when ``validate(_:)`` returns `nil`.
    public static func isValid(_ value: String) -> Bool {
        validate(value) == nil
    }

    /// The form that is validated and stored. The identifier as the validator reads it: separators
    /// removed (none; the value is taken exactly as given); nothing else is touched.
    ///
    /// It never fails: validation, not normalization, decides whether a value is acceptable.
    /// Applying it twice gives the same result as applying it once.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: The compact form.
    public static func compact(_ value: String) -> String {
        String(decoding: compactUnchecked(Array(value.utf8)), as: UTF8.self)
    }

    /// Validates the identifier and keeps its ``compact(_:)`` form.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: The validated identifier.
    /// - Throws: The ``ErrorKind`` of the first rule broken.
    public static func parse(_ value: String) throws -> ZhongguoJuminShenfenzhengHaoma {
        let compact = compactUnchecked(Array(value.utf8))
        if let error = validateCompact(compact) {
            throw error
        }
        return ZhongguoJuminShenfenzhengHaoma(compact: compact)
    }

    /// Validates the identifier as ``parse(_:)`` does, or returns `nil` when it is not valid.
    ///
    /// - Parameter description: The identifier as typed.
    public init?(_ description: String) {
        guard let parsed = try? ZhongguoJuminShenfenzhengHaoma.parse(description) else {
            return nil
        }
        self = parsed
    }

    /// The compact form, without separators.
    public var description: String {
        value
    }

    /// Two values are equal when the UTF-8 bytes of their compact forms are equal.
    public static func == (lhs: ZhongguoJuminShenfenzhengHaoma, rhs: ZhongguoJuminShenfenzhengHaoma) -> Bool {
        lhs.value.utf8.elementsEqual(rhs.value.utf8)
    }

    /// Hashes the UTF-8 bytes of the compact form, consistently with `==`.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(value.utf8.count)
        for byte in value.utf8 {
            hasher.combine(byte)
        }
    }

    /// Orders values by the UTF-8 bytes of their compact forms, as the Rust crate does.
    public static func < (lhs: ZhongguoJuminShenfenzhengHaoma, rhs: ZhongguoJuminShenfenzhengHaoma) -> Bool {
        lhs.value.utf8.lexicographicallyPrecedes(rhs.value.utf8)
    }

    /// Decodes a single string and validates it as ``parse(_:)`` does.
    ///
    /// - Throws: `DecodingError.dataCorrupted`, whose description is the ``ErrorKind``'s fixed
    ///   message (never the input), when the string is not valid.
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        let compact = compactUnchecked(Array(text.utf8))
        if let error = validateCompact(compact) {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: error.description)
        }
        self.init(compact: compact)
    }

    /// Encodes the compact form as a single string.
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the UTF-8 bytes of the compact form and applies the scheme's rules
// in order, returning the first rule broken, or nil when every rule passes. It returns exactly
// what the Rust crate's validator returns for the same input.

private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    let b = s
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    let shape = !b.isEmpty
        && b[..<(b.count - 1)].allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
        && ((b[b.count - 1] >= UInt8(ascii: "0") && b[b.count - 1] <= UInt8(ascii: "9"))
            || b[b.count - 1] == UInt8(ascii: "X"))
    if !shape {
        return .characters
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if b.count != 18 {
        return .length
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if !isCalendarDate(field(s[6..<10]), field(s[10..<12]), field(s[12..<14])) {
        return .date
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    // The weighted sum modulo 11 selects the check character.
    let index = weightedSum(digitsOf(s[0..<17]), weights) % 11
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return Array("10X98765432".utf8)[index] == b[17] ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // The number has no separators to strip, so the value is used exactly as given.
    value
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies.

/// The value of each byte of an all-digit string, indexed from 0.
private func digitsOf(_ s: some Collection<UInt8>) -> [Int] {
    s.map { Int($0) - 48 }
}

/// The decimal value of an all-digit string; a value too large saturates at UInt64.max.
private func number(_ s: some Collection<UInt8>) -> UInt64 {
    var n: UInt64 = 0
    for b in s {
        let d = UInt64(b &- 48)
        if n > (UInt64.max - d) / 10 {
            n = UInt64.max
        } else {
            n = n * 10 + d
        }
    }
    return n
}

/// The decimal value of a short all-digit field (a day, a month, a year); saturates at Int32.max.
private func field(_ s: some Collection<UInt8>) -> Int {
    Int(min(number(s), UInt64(Int32.max)))
}

/// The sum of each digit times its weight, over as many digits as both arrays have.
private func weightedSum(_ digits: [Int], _ weights: [Int]) -> Int {
    zip(digits, weights).reduce(0) { $0 + $1.0 * $1.1 }
}

/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
private func isCalendarDate(_ year: Int, _ month: Int, _ day: Int) -> Bool {
    let leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    let last: Int
    switch month {
    case 1, 3, 5, 7, 8, 10, 12:
        last = 31
    case 4, 6, 9, 11:
        last = 30
    case 2:
        last = leap ? 29 : 28
    default:
        return false
    }
    return day >= 1 && day <= last
}
