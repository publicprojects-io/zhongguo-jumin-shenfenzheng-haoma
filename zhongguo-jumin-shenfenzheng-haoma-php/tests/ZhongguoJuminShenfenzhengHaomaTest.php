<?php

declare(strict_types=1);

namespace PublicProjects\ZhongguoJuminShenfenzhengHaoma\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ErrorKind;
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\IdentifierException;
use PublicProjects\ZhongguoJuminShenfenzhengHaoma\ZhongguoJuminShenfenzhengHaoma;

final class ZhongguoJuminShenfenzhengHaomaTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['11010519491231002X', null],
            ['11010519491331002X', ErrorKind::Date],
            ['11010519491231002', ErrorKind::Length],
            ['01010519491231002X', ErrorKind::Checksum],
            ['110105200002290021', null],
            ['11010519000229002X', ErrorKind::Date],
            ['11010519491231002x', ErrorKind::Characters],
            ['110105491231002', ErrorKind::Length],
            ['§1010519491231002X', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, ZhongguoJuminShenfenzhengHaoma::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('11010519491231002X', null);
        self::assertTrue(ZhongguoJuminShenfenzhengHaoma::isValid('11010519491231002X'));
        $id = ZhongguoJuminShenfenzhengHaoma::parse('11010519491231002X');
        self::assertSame(ZhongguoJuminShenfenzhengHaoma::compact('11010519491231002X'), $id->value());
        self::assertSame('11010519491231002X', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = ZhongguoJuminShenfenzhengHaoma::tryParse('11010519491231002X');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(ZhongguoJuminShenfenzhengHaoma::parse(ZhongguoJuminShenfenzhengHaoma::compact('11010519491231002X'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"11010519491231002X"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, ZhongguoJuminShenfenzhengHaoma::isValid($value));
        if ($expected === null) {
            self::assertSame(ZhongguoJuminShenfenzhengHaoma::compact($value), ZhongguoJuminShenfenzhengHaoma::parse($value)->value());
        } else {
            try {
                ZhongguoJuminShenfenzhengHaoma::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(ZhongguoJuminShenfenzhengHaoma::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = ZhongguoJuminShenfenzhengHaoma::compact($value);
        self::assertSame($once, ZhongguoJuminShenfenzhengHaoma::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '11010519491231002X', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = ZhongguoJuminShenfenzhengHaoma::validate($value);
            self::assertSame($result === null, ZhongguoJuminShenfenzhengHaoma::isValid($value));
            $once = ZhongguoJuminShenfenzhengHaoma::compact($value);
            self::assertSame($once, ZhongguoJuminShenfenzhengHaoma::compact($once));
            self::assertSame($result, ZhongguoJuminShenfenzhengHaoma::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§1010519491231002X', ErrorKind::Characters);
        try {
            ZhongguoJuminShenfenzhengHaoma::parse('§1010519491231002X');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testCoversWorkedCases(): void
    {
        $this->expect('01010519491231002X', ErrorKind::Checksum);
    }

    public function testChecksCheckXAndLeapYears(): void
    {
        $this->expect('11010519491231002X', null);
        $this->expect('110105200002290021', null);
        $this->expect('11010519000229002X', ErrorKind::Date);
        $this->expect('11010519491231002x', ErrorKind::Characters);
        $this->expect('110105491231002', ErrorKind::Length);
    }
}
