"""
Validate the Resident Identity Card Number of China (居民身份证号码 (Jūmín Shēnfènzhèng Hàomǎ)).

Eighteen characters under national standard GB 11643. The first six digits encode the region of
registration; the next eight encode date of birth (YYYYMMDD); the next three are a sequence number
whose last digit's parity encodes sex (odd male, even female); the eighteenth character is a check
character computed with the ISO 7064:1983 MOD 11-2 algorithm over the first seventeen digits — a
value of 10 is written as the letter X.

Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a check
(a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in 10X98765432
(ISO 7064 MOD 11-2).

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``DATE``: the embedded date of birth is not a real calendar date.
- ``CHECKSUM``: the check digit or check letter does not match the rest of the number, which usually
  means a typing mistake.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_zhongguo_jumin_shenfenzheng_haoma import (
        ZhongguoJuminShenfenzhengHaoma,
        validate,
    )

    validate("11010519491231002X")  # None
    number = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X")
    number.value  # "11010519491231002X"

This package is the Python twin of the Rust crate zhongguo-jumin-shenfenzheng-haoma: same rules,
same error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "ZhongguoJuminShenfenzhengHaoma",
    "compact",
    "is_valid",
    "validate",
]

__version__ = "0.1.0"


class ErrorKind(enum.Enum):
    """
    Why an identifier failed validation: which rule it broke.

    :func:`validate` reports the first rule broken. The members are the same in every
    identifier package of this family, and match the Rust crates' ``Error`` variants; a
    member's value is the Rust variant name. A member carries no part of the rejected input,
    so it is safe to log.
    """

    #: Characters that cannot appear in this identifier. For this identifier: a character outside
    #: the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or
    #: a symbol.
    CHARACTERS = "Characters"

    #: The wrong number of characters. For this identifier: too few or too many characters once
    #: separators are removed.
    LENGTH = "Length"

    #: The check digit or check letter does not match. For this identifier: the check digit or check
    #: letter does not match the rest of the number, which usually means a typing mistake.
    CHECKSUM = "Checksum"

    #: An embedded date of birth that is not a real calendar date. For this identifier: the embedded
    #: date of birth is not a real calendar date.
    DATE = "Date"

    #: Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    #: serial). Never reported by this identifier; it exists so that every identifier package has
    #: the same error kinds.
    STRUCTURE = "Structure"

    @property
    def description(self) -> str:
        """
        A short lower-case description of the rule, the same text as the Rust crate's
        ``Display``. It never contains any part of the input.
        """
        return _DESCRIPTIONS[self]


_DESCRIPTIONS: dict[ErrorKind, str] = {
    ErrorKind.CHARACTERS: "characters that cannot appear in this identifier",
    ErrorKind.LENGTH: "the wrong number of characters",
    ErrorKind.CHECKSUM: "the check digit or check letter does not match",
    ErrorKind.DATE: "an embedded date that is not a real calendar date",
    ErrorKind.STRUCTURE: "a structural rule of the scheme is broken",
}


class IdentifierError(ValueError):
    """
    Raised by :meth:`ZhongguoJuminShenfenzhengHaoma.parse` for a value that :func:`validate`
    rejects.

    Its :attr:`kind` names the rule broken and its message is that rule's
    :attr:`ErrorKind.description`; neither contains any part of the input, so it is safe to log.
    """

    kind: ErrorKind
    """The rule the value broke."""

    def __init__(self, kind: ErrorKind) -> None:
        super().__init__(kind.description)
        self.kind = kind

    def __reduce__(self) -> tuple[type[IdentifierError], tuple[ErrorKind]]:
        return (IdentifierError, (self.kind,))


def _require_str(value: object) -> None:
    """Raise TypeError for a value that is not a string, without echoing the value."""
    if not isinstance(value, str):
        raise TypeError(f"expected str, got {type(value).__name__}")


def validate(value: str) -> ErrorKind | None:
    """
    Validate a Resident Identity Card Number (China). The value is first reduced to its compact
    form; the rules then run in order and the first one broken is returned.

    Returns None when every rule passes. A passing value is well formed; it is not proof that
    the identifier was issued.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    # Separators are removed first, then the identifier's own rules run on what remains.
    return _validate_compact(_compact_unchecked(value))


def is_valid(value: str) -> bool:
    """
    True when :func:`validate` accepts the identifier.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    return validate(value) is None


def compact(value: str) -> str:
    """
    The identifier as the validator reads it: separators removed (none; the value is taken exactly
    as given); nothing else is touched.

    :func:`validate` calls this first, and :class:`ZhongguoJuminShenfenzhengHaoma` stores its
    result. It never fails on a string: validation, not normalization, decides whether a value is
    acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class ZhongguoJuminShenfenzhengHaoma:
    """
    A Resident Identity Card Number (China) that has passed validate, held in its compact form.

    Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
    check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
    10X98765432 (ISO 7064 MOD 11-2).

    Constructing one validates first (``ZhongguoJuminShenfenzhengHaoma(value)`` and :meth:`parse`
    raise :class:`IdentifierError`; :meth:`try_parse` returns None), so holding one proves the value
    is well formed. Instances are immutable. Equality, hashing and ordering use the compact form, so
    two spellings of the same identifier are equal.
    """

    __slots__ = ("_value",)

    _value: str

    def __init__(self, value: str) -> None:
        """
        Validate ``value`` and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        kind = validate(value)
        if kind is not None:
            raise IdentifierError(kind)
        object.__setattr__(self, "_value", _compact_unchecked(value))

    @classmethod
    def parse(cls, value: str) -> ZhongguoJuminShenfenzhengHaoma:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> ZhongguoJuminShenfenzhengHaoma | None:
        """
        Like :meth:`parse`, but return None instead of raising for an invalid value.

        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value) if is_valid(value) else None

    @property
    def value(self) -> str:
        """The identifier in its compact form."""
        return self._value

    def __str__(self) -> str:
        """The compact form, without separators."""
        return self._value

    def __repr__(self) -> str:
        return f"ZhongguoJuminShenfenzhengHaoma({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, ZhongguoJuminShenfenzhengHaoma):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, ZhongguoJuminShenfenzhengHaoma):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("ZhongguoJuminShenfenzhengHaoma is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("ZhongguoJuminShenfenzhengHaoma is immutable")

    def __reduce__(self) -> tuple[type[ZhongguoJuminShenfenzhengHaoma], tuple[str]]:
        return (ZhongguoJuminShenfenzhengHaoma, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Character set: all digits, except that the last character (the check) may be X, which
    # stands for the value 10. Lower-case x or any other character is Characters. (A non-ASCII
    # character fails here, so from now on len(s) is the Rust byte length.)
    shape = (
        s != "" and all("0" <= c <= "9" for c in s[:-1]) and ("0" <= s[-1] <= "9" or s[-1] == "X")
    )
    if not shape:
        return ErrorKind.CHARACTERS
    # Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if len(s) != 18:
        return ErrorKind.LENGTH
    # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    # exactly; a date that does not exist is Date.
    if not _is_calendar_date(_field(s[6:10]), _field(s[10:12]), _field(s[12:14])):
        return ErrorKind.DATE
    # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    # The weighted sum modulo 11 selects the check character.
    index = _weighted_sum(_digits_of(s[:17]), weights) % 11
    # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    # down to 2. The selected character must equal the 18th, else Checksum.
    return None if "10X98765432"[index] == s[17] else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # The number has no separators to strip, so the value is used exactly as given.
    return value


# ---------------------------------------------------------------------------------------------
# Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
# packages share no code and have no dependencies.


def _digits_of(s: str) -> list[int]:
    """The value of each character of an all-digit string."""
    return [ord(c) - 48 for c in s]


def _number(s: str) -> int:
    """The decimal value of an all-digit string; a value too large for a Rust u64 saturates,
    as the Rust twin's does."""
    n = 0
    for c in s:
        n = min(n * 10 + (ord(c) - 48), 18446744073709551615)
    return n


def _field(s: str) -> int:
    """The decimal value of a short all-digit field (a day, a month, a year); saturates at the
    largest Rust u32, as the Rust twin's does."""
    return min(_number(s), 4294967295)


def _weighted_sum(digits: list[int], weights: list[int]) -> int:
    """The sum of each digit times its weight, over as many digits as both lists have."""
    return sum(d * w for d, w in zip(digits, weights, strict=False))


def _is_calendar_date(year: int, month: int, day: int) -> bool:
    """True when year, month (1 to 12) and day name a real calendar day; the year is a full
    year."""
    leap = (year % 4 == 0 and year % 100 != 0) or year % 400 == 0
    if month in (1, 3, 5, 7, 8, 10, 12):
        last = 31
    elif month in (4, 6, 9, 11):
        last = 30
    elif month == 2:
        last = 29 if leap else 28
    else:
        return False
    return 1 <= day <= last
