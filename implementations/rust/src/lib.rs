//! # Resident Identity Card Number — China
//!
//! Validate the Resident Identity Card Number of China (居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ)).
//!
//! Eighteen characters under national standard GB 11643. The first six digits encode the region of
//! registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
//! number whose last digit's parity encodes sex (odd male, even female); the eighteenth character
//! is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
//! digits — a value of 10 is written as the letter X.
//!
//! **Where to find it:** Printed on the Resident Identity Card (居民身份证) and required for essentially
//! all administrative services in China, including medical insurance enrolment.
//!
//! |  |  |
//! |---|---|
//! | Country | China (中国 (Zhongguo)), ISO 3166 code `CN` |
//! | Identifier | Resident Identity Card Number |
//! | Native name | 居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! Eighteen characters under national standard GB 11643. The first six digits encode the region of
//! registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence
//! number whose last digit's parity encodes sex (odd male, even female); the eighteenth character
//! is a check character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen
//! digits — a value of 10 is written as the letter X.
//!
//! ## Validation rules
//!
//! Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
//! check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
//! 10X98765432 (ISO 7064 MOD 11-2).
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Date`]: the embedded date of birth is not a real calendar date.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier as the validator reads it: separators removed (none; the value is taken exactly
//! as given); nothing else is touched. See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use zhongguo_jumin_shenfenzheng_haoma::{is_valid, validate, Error};
//!
//! assert_eq!(validate("11010519491231002X"), Ok(()));
//! assert!(is_valid("11010519491231002X"));
//! assert_eq!(validate("§1010519491231002X"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use zhongguo_jumin_shenfenzheng_haoma::{validate, Error};
//!
//! match validate("11010519491231002X") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`ZhongguoJuminShenfenzhengHaoma`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use zhongguo_jumin_shenfenzheng_haoma::ZhongguoJuminShenfenzhengHaoma;
//!
//! let id: ZhongguoJuminShenfenzhengHaoma = "11010519491231002X".parse()?;
//! assert_eq!(id.as_str(), "11010519491231002X");
//! # Ok::<(), zhongguo_jumin_shenfenzheng_haoma::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use zhongguo_jumin_shenfenzheng_haoma::{validate, Error};
//!
//! assert_eq!(validate("11010519491231002X"), Ok(()));
//! assert_eq!(validate("11010519491331002X"), Err(Error::Date));
//! assert_eq!(validate("11010519491231002"), Err(Error::Length));
//! assert_eq!(validate("01010519491231002X"), Err(Error::Checksum));
//! assert_eq!(validate("110105200002290021"), Ok(()));
//! assert_eq!(validate("11010519000229002X"), Err(Error::Date));
//! assert_eq!(validate("11010519491231002x"), Err(Error::Characters));
//! assert_eq!(validate("110105491231002"), Err(Error::Length));
//! assert_eq!(validate("§1010519491231002X"), Err(Error::Characters));
//! ```
//!
//! ## Privacy
//!
//! A national identifier is personal data. Validate it where it is entered, store it only where
//! it is needed, and keep it out of logs, URLs and error messages. This crate never logs, stores or
//! transmits anything; [`Error`] values carry no part of the input.
//!
//! ## Specification
//!
//! The contract this crate implements, with every rule and worked example, is in `spec/index.md`
//! in the crate's source. The spec is the source of truth: a change to a rule changes the spec,
//! the code, this documentation and the tests together.
//!
//! ## References
//!
//! - [Resident Identity Card](https://en.wikipedia.org/wiki/Resident_Identity_Card)
//! - Lily Design System `zhongguo-jumin-shenfenzheng-haoma-input` and `zhongguo-jumin-shenfenzheng-haoma-view` components, whose documented format
//!   and validator this crate follows.
//!
#![forbid(unsafe_code)]
#![deny(missing_docs)]
#![deny(clippy::pedantic)]

use core::fmt;
use core::str::FromStr;

/// Why an identifier failed validation: which rule it broke.
///
/// [`validate`] reports the first rule broken. The variants are the same in every identifier
/// crate of this family, so code that handles several identifiers can treat their errors alike.
/// An `Error` carries no part of the rejected input, so it is safe to log.
///
/// # Examples
///
/// ```
/// use zhongguo_jumin_shenfenzheng_haoma::{validate, Error};
///
/// let error = validate("§1010519491231002X").unwrap_err();
/// assert_eq!(error, Error::Characters);
/// assert_eq!(error.to_string(), "characters that cannot appear in this identifier");
/// ```
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Error {
    /// Characters that cannot appear in this identifier. This crate reports it for a character
    /// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
    /// letter, or a symbol.
    ///
    /// ```
    /// assert_eq!(zhongguo_jumin_shenfenzheng_haoma::validate("11010519491231002x"), Err(zhongguo_jumin_shenfenzheng_haoma::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(zhongguo_jumin_shenfenzheng_haoma::validate("11010519491231002"), Err(zhongguo_jumin_shenfenzheng_haoma::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(zhongguo_jumin_shenfenzheng_haoma::validate("01010519491231002X"), Err(zhongguo_jumin_shenfenzheng_haoma::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(zhongguo_jumin_shenfenzheng_haoma::validate("11010519491331002X"), Err(zhongguo_jumin_shenfenzheng_haoma::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This identifier's rules never report this variant; it exists so that every
    /// identifier crate has the same error type.
    Structure,
}

/// Writes a short lower-case description of the rule that failed, suitable for a log line or
/// as the basis of a user-facing message.
impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::Characters => "characters that cannot appear in this identifier",
            Self::Length => "the wrong number of characters",
            Self::Checksum => "the check digit or check letter does not match",
            Self::Date => "an embedded date that is not a real calendar date",
            Self::Structure => "a structural rule of the scheme is broken",
        })
    }
}

/// `Error` is a standard error, so it works with `?`, `Box<dyn std::error::Error>` and error
/// reporting crates.
impl std::error::Error for Error {}

/// Short alias used by the validator below, so that each rule reads `Err(E::Checksum)`.
type E = Error;

/// Validates a Resident Identity Card Number (China).
///
/// Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
/// check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
/// 10X98765432 (ISO 7064 MOD 11-2).
///
/// The value is first reduced to its [`compact`] form; the rules then run in order and the
/// first one broken is returned.
///
/// # Arguments
///
/// * `value` — the identifier as typed or stored, with or without separators.
///
/// # Returns
///
/// `Ok(())` when every rule passes. A passing value is well formed; it is not proof that the
/// identifier was issued.
///
/// # Errors
///
/// - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - [`Error::Length`]: too few or too many characters once separators are removed.
/// - [`Error::Date`]: the embedded date of birth is not a real calendar date.
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use zhongguo_jumin_shenfenzheng_haoma::{validate, Error};
///
/// assert_eq!(validate("11010519491231002X"), Ok(()));
/// assert_eq!(validate("§1010519491231002X"), Err(Error::Characters));
/// ```
pub fn validate(value: &str) -> Result<(), Error> {
    // Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(&compact(value))
}

/// True when [`validate`] accepts the identifier.
///
/// Use it where only a yes or no is needed, such as filtering a list; use [`validate`] when the
/// reason for a rejection matters.
///
/// # Examples
///
/// ```
/// use zhongguo_jumin_shenfenzheng_haoma::is_valid;
///
/// assert!(is_valid("11010519491231002X"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Resident Identity Card Number (China) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`ZhongguoJuminShenfenzhengHaoma::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `ZhongguoJuminShenfenzhengHaoma` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use zhongguo_jumin_shenfenzheng_haoma::ZhongguoJuminShenfenzhengHaoma;
///
/// let id: ZhongguoJuminShenfenzhengHaoma = "11010519491231002X".parse()?;
/// assert_eq!(id.as_str(), "11010519491231002X");
/// assert_eq!(id.to_string(), "11010519491231002X");
/// # Ok::<(), zhongguo_jumin_shenfenzheng_haoma::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct ZhongguoJuminShenfenzhengHaoma(String);

impl ZhongguoJuminShenfenzhengHaoma {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use zhongguo_jumin_shenfenzheng_haoma::{ZhongguoJuminShenfenzhengHaoma, Error};
    ///
    /// assert!(ZhongguoJuminShenfenzhengHaoma::parse("11010519491231002X").is_ok());
    /// assert_eq!(ZhongguoJuminShenfenzhengHaoma::parse("§1010519491231002X"), Err(Error::Characters));
    /// ```
    pub fn parse(value: &str) -> Result<Self, Error> {
        let normalized = compact(value);
        validate_compact(&normalized)?;
        Ok(Self(normalized))
    }

    /// The identifier in its [`compact`] form.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = zhongguo_jumin_shenfenzheng_haoma::ZhongguoJuminShenfenzhengHaoma::parse("11010519491231002X").unwrap();
    /// assert_eq!(id.as_str(), "11010519491231002X");
    /// ```
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }

    /// The identifier in its [`compact`] form, as an owned string.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = zhongguo_jumin_shenfenzheng_haoma::ZhongguoJuminShenfenzhengHaoma::parse("11010519491231002X").unwrap();
    /// assert_eq!(id.into_string(), "11010519491231002X");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`ZhongguoJuminShenfenzhengHaoma::parse`], so `"...".parse::<ZhongguoJuminShenfenzhengHaoma>()` validates.
impl FromStr for ZhongguoJuminShenfenzhengHaoma {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`ZhongguoJuminShenfenzhengHaoma::parse`], so `ZhongguoJuminShenfenzhengHaoma::try_from("...")` validates.
impl TryFrom<&str> for ZhongguoJuminShenfenzhengHaoma {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for ZhongguoJuminShenfenzhengHaoma {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for ZhongguoJuminShenfenzhengHaoma {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    let b = s.as_bytes();
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    let shape = !b.is_empty()
        && b[..b.len() - 1].iter().all(u8::is_ascii_digit)
        && (b[b.len() - 1].is_ascii_digit() || b[b.len() - 1] == b'X');
    if !shape {
        return Err(E::Characters);
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if b.len() != 18 {
        return Err(E::Length);
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if !is_calendar_date(field(&s[6..10]), field(&s[10..12]), field(&s[12..14])) {
        return Err(E::Date);
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    let index = weighted_sum(&digits_of(&s[..17]), &weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    if b"10X98765432"[usize::try_from(index).unwrap_or(0)] == b[17] {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
/// The identifier as the validator reads it: separators removed (none; the value is taken exactly
/// as given); nothing else is touched.
///
/// [`validate`] calls this first, and [`ZhongguoJuminShenfenzhengHaoma`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(zhongguo_jumin_shenfenzheng_haoma::compact("11010519491231002X"), "11010519491231002X");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    // The number has no separators to strip, so the value is used exactly as given.
    value.to_string()
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier crate carries its own copy of the helpers it uses, so the
// crates share no code and have no dependencies.

/// The value of each character of an all-digit string.
fn digits_of(s: &str) -> Vec<u32> {
    s.bytes().map(|b| u32::from(b.wrapping_sub(b'0'))).collect()
}

/// The decimal value of an all-digit string; long input saturates.
fn number(s: &str) -> u64 {
    s.bytes().fold(0u64, |n, b| {
        n.saturating_mul(10)
            .saturating_add(u64::from(b.wrapping_sub(b'0')))
    })
}

/// The decimal value of a short all-digit field (a day, a month, a year).
fn field(s: &str) -> u32 {
    u32::try_from(number(s)).unwrap_or(u32::MAX)
}

/// The sum of each digit times its weight, over as many digits as there are weights.
fn weighted_sum(digits: &[u32], weights: &[u32]) -> u32 {
    digits.iter().zip(weights).map(|(d, w)| d * w).sum()
}

/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
fn is_calendar_date(year: u32, month: u32, day: u32) -> bool {
    let leap = (year.is_multiple_of(4) && !year.is_multiple_of(100)) || year.is_multiple_of(400);
    let last = match month {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 if leap => 29,
        2 => 28,
        _ => return false,
    };
    (1..=last).contains(&day)
}

/// The README's code examples, compiled and run as doctests so that the README cannot drift
/// from the code.
#[cfg(doctest)]
#[doc = include_str!("../README.md")]
pub struct ReadmeDoctests;

#[cfg(test)]
mod tests {
    use super::*;

    /// The documented example is valid, and every constructor agrees with `validate`.
    #[test]
    fn example_is_valid() {
        assert_eq!(validate("11010519491231002X"), Ok(()));
        assert!(is_valid("11010519491231002X"));
        let id = ZhongguoJuminShenfenzhengHaoma::parse("11010519491231002X").unwrap();
        assert_eq!(id.as_str(), compact("11010519491231002X"));
        assert_eq!(id.as_str(), "11010519491231002X");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            ZhongguoJuminShenfenzhengHaoma::try_from("11010519491231002X"),
            Ok(id.clone())
        );
        assert_eq!(
            "11010519491231002X".parse::<ZhongguoJuminShenfenzhengHaoma>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("11010519491231002X"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("11010519491231002X"), Ok(()));
        assert_eq!(validate("11010519491331002X"), Err(E::Date));
        assert_eq!(validate("11010519491231002"), Err(E::Length));
        assert_eq!(validate("01010519491231002X"), Err(E::Checksum));
        assert_eq!(validate("110105200002290021"), Ok(()));
        assert_eq!(validate("11010519000229002X"), Err(E::Date));
        assert_eq!(validate("11010519491231002x"), Err(E::Characters));
        assert_eq!(validate("110105491231002"), Err(E::Length));
        assert_eq!(validate("§1010519491231002X"), Err(E::Characters));
    }

    /// Invariant: `compact` is idempotent, and validating a value or its compact form agrees.
    #[test]
    fn compact_is_idempotent() {
        for (value, _) in WORKED {
            let once = compact(value);
            assert_eq!(compact(&once), once);
            assert_eq!(validate(value), validate(&once));
        }
    }

    /// Invariant: validation is total. No input panics, including multi-byte characters at
    /// every position and strings of every length up to well past the identifier's.
    #[test]
    fn never_panics() {
        let example: Vec<char> = "11010519491231002X".chars().collect();
        for i in 0..example.len() {
            for replacement in ['é', '€', '𝟘', '\u{0}', 'a', 'Z', '-', ' '] {
                let mut chars = example.clone();
                chars[i] = replacement;
                let value: String = chars.iter().collect();
                let _ = validate(&value);
                let _ = compact(&value);
            }
        }
        // A two-byte character in place of two one-byte characters keeps the byte length the
        // same, which catches a validator that checks the length in bytes and then slices.
        for i in 0..example.len().saturating_sub(1) {
            for replacement in ['é', 'ß', 'Ñ'] {
                let mut chars = example.clone();
                chars[i] = replacement;
                chars.remove(i + 1);
                let _ = validate(&chars.iter().collect::<String>());
            }
        }
        for n in 0..40 {
            for c in ['0', '9', 'A', 'é', '€', '§'] {
                let _ = validate(&c.to_string().repeat(n));
            }
        }
    }

    /// Invariant: an `Error` displays as a fixed description and never echoes the input.
    #[test]
    fn errors_do_not_echo_input() {
        let error = validate("§1010519491231002X").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("11010519491231002X", Ok(())),
        ("11010519491331002X", Err(Error::Date)),
        ("11010519491231002", Err(Error::Length)),
        ("01010519491231002X", Err(Error::Checksum)),
        ("110105200002290021", Ok(())),
        ("11010519000229002X", Err(Error::Date)),
        ("11010519491231002x", Err(Error::Characters)),
        ("110105491231002", Err(Error::Length)),
        ("§1010519491231002X", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("01010519491231002X"), Err(E::Checksum));
    }

    #[test]
    fn checks_check_x_and_leap_years() {
        assert_eq!(validate("11010519491231002X"), Ok(()));
        assert_eq!(validate("110105200002290021"), Ok(()));
        assert_eq!(validate("11010519000229002X"), Err(E::Date));
        assert_eq!(validate("11010519491231002x"), Err(E::Characters));
        assert_eq!(validate("110105491231002"), Err(E::Length));
    }
}
