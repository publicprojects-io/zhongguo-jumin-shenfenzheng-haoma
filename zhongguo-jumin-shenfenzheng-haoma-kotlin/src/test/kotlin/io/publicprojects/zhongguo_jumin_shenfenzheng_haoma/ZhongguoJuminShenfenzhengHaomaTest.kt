package io.publicprojects.zhongguo_jumin_shenfenzheng_haoma

import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma.Companion.compact
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma.Companion.isValid
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma.Companion.parse
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma.Companion.parseOrNull
import io.publicprojects.zhongguo_jumin_shenfenzheng_haoma.ZhongguoJuminShenfenzhengHaoma.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ZhongguoJuminShenfenzhengHaomaTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "11010519491231002X" to null,
            "11010519491331002X" to ErrorKind.DATE,
            "11010519491231002" to ErrorKind.LENGTH,
            "01010519491231002X" to ErrorKind.CHECKSUM,
            "110105200002290021" to null,
            "11010519000229002X" to ErrorKind.DATE,
            "11010519491231002x" to ErrorKind.CHARACTERS,
            "110105491231002" to ErrorKind.LENGTH,
            "\u00a71010519491231002X" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("11010519491231002X", null)
        assertTrue(isValid("11010519491231002X"))
        val id = parse("11010519491231002X")
        assertEquals(compact("11010519491231002X"), id.value)
        assertEquals("11010519491231002X", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("11010519491231002X"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("11010519491231002X")).hashCode())
        assertEquals(0, id.compareTo(parse("11010519491231002X")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "11010519491231002X".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a71010519491231002X", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a71010519491231002X") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun coversWorkedCases() {
        expect("01010519491231002X", ErrorKind.CHECKSUM)
    }

    @Test
    fun checksCheckXAndLeapYears() {
        expect("11010519491231002X", null)
        expect("110105200002290021", null)
        expect("11010519000229002X", ErrorKind.DATE)
        expect("11010519491231002x", ErrorKind.CHARACTERS)
        expect("110105491231002", ErrorKind.LENGTH)
    }
}
