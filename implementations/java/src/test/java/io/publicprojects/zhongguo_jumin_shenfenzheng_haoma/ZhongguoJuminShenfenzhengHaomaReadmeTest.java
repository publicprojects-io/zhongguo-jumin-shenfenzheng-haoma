// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.zhongguo_jumin_shenfenzheng_haoma;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class ZhongguoJuminShenfenzhengHaomaReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "11010519491231002X";
        if (ZhongguoJuminShenfenzhengHaoma.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(ZhongguoJuminShenfenzhengHaoma.isValid(typed));
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    void tutorial2() {
        java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
                case CHARACTERS -> "This number contains characters that are not allowed.";
                case LENGTH -> "This number has the wrong number of characters.";
                case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
                case DATE -> "The date of birth in this number is not a real date.";
                case STRUCTURE -> "This number does not follow the issuing rules.";
        };

        Optional<ErrorKind> error = ZhongguoJuminShenfenzhengHaoma.validate("\u00a71010519491231002X");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        ZhongguoJuminShenfenzhengHaoma id = ZhongguoJuminShenfenzhengHaoma.parse("11010519491231002X");
        assertEquals("11010519491231002X", id.value());
        assertEquals("stored 18 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("11010519491231002X", ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("11010519491231002X", "\u00a71010519491231002X", "");
        List<String> accepted = inputs.stream().filter(ZhongguoJuminShenfenzhengHaoma::isValid).toList();
        assertEquals(List.of("11010519491231002X"), accepted);

        long problems = inputs.stream().map(ZhongguoJuminShenfenzhengHaoma::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> ZhongguoJuminShenfenzhengHaoma.parse("\u00a71010519491231002X"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(ZhongguoJuminShenfenzhengHaoma.tryParse("\u00a71010519491231002X").isEmpty());
    }
}
