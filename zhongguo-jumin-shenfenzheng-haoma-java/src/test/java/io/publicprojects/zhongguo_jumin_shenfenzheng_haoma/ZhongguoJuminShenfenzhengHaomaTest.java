package io.publicprojects.zhongguo_jumin_shenfenzheng_haoma;

import static io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class ZhongguoJuminShenfenzhengHaomaTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"11010519491231002X", null},
            new Object[] {"11010519491331002X", ErrorKind.DATE},
            new Object[] {"11010519491231002", ErrorKind.LENGTH},
            new Object[] {"01010519491231002X", ErrorKind.CHECKSUM},
            new Object[] {"110105200002290021", null},
            new Object[] {"11010519000229002X", ErrorKind.DATE},
            new Object[] {"11010519491231002x", ErrorKind.CHARACTERS},
            new Object[] {"110105491231002", ErrorKind.LENGTH},
            new Object[] {"\u00a71010519491231002X", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("11010519491231002X", null);
        assertTrue(isValid("11010519491231002X"));
        ZhongguoJuminShenfenzhengHaoma id = parse("11010519491231002X");
        assertEquals(compact("11010519491231002X"), id.value());
        assertEquals("11010519491231002X", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("11010519491231002X"));
        assertEquals(id.hashCode(), tryParse("11010519491231002X").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("11010519491231002X")));
    }

    @ParameterizedTest
    @MethodSource("worked")
    void workedExamples(String value, ErrorKind expected) {
        expect(value, expected);
        assertEquals(expected == null, isValid(value));
        if (expected == null) {
            assertEquals(compact(value), parse(value).value());
        } else {
            IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse(value));
            assertEquals(expected, thrown.kind());
            assertTrue(tryParse(value).isEmpty());
        }
    }

    @ParameterizedTest
    @MethodSource("worked")
    void compactIsIdempotent(String value, ErrorKind expected) {
        String once = compact(value);
        assertEquals(once, compact(once));
        expect(once, expected);
    }

    @Test
    void validationIsTotal() {
        String[] chars = "11010519491231002X".codePoints().mapToObj(Character::toString).toArray(String[]::new);
        for (int i = 0; i < chars.length; i++) {
            for (String replacement : List.of("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                String[] copy = chars.clone();
                copy[i] = replacement;
                String value = String.join("", copy);
                assertDoesNotThrow(() -> validate(value));
                assertDoesNotThrow(() -> compact(value));
            }
        }
        for (int i = 0; i + 1 < chars.length; i++) {
            for (String replacement : List.of("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                String value = String.join("", Arrays.copyOfRange(chars, 0, i)) + replacement
                        + String.join("", Arrays.copyOfRange(chars, i + 2, chars.length));
                assertDoesNotThrow(() -> validate(value));
            }
        }
        for (int n = 0; n < 40; n++) {
            for (String c : List.of("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                String value = c.repeat(n);
                assertDoesNotThrow(() -> validate(value));
            }
        }
        assertThrows(NullPointerException.class, () -> validate(null));
        assertThrows(NullPointerException.class, () -> compact(null));
        assertThrows(NullPointerException.class, () -> parse(null));
    }

    @Test
    void errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a71010519491231002X", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a71010519491231002X"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertEquals(ErrorKind.CHARACTERS.description(), thrown.getMessage());
        assertFalse(thrown.getMessage().contains("\u00a7"));
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description());
        assertEquals(
                List.of(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
                List.of(ErrorKind.values()));
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    void coversWorkedCases() {
        expect("01010519491231002X", ErrorKind.CHECKSUM);
    }

    @Test
    void checksCheckXAndLeapYears() {
        expect("11010519491231002X", null);
        expect("110105200002290021", null);
        expect("11010519000229002X", ErrorKind.DATE);
        expect("11010519491231002x", ErrorKind.CHARACTERS);
        expect("110105491231002", ErrorKind.LENGTH);
    }
}
