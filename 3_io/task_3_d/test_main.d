// Тесты к задаче 3.3: проверяем внутренние функции main.d.
// Язык: D 2.113.0. Запуск: dmd -unittest -main -run test_main.d
module test_main;

import std.format : format;
import std.stdio : writeln;

import main;

int failed = 0;

// Сравнивает полученное с ожидаемым: печатает OK или FAIL.
void check(string name, string got, string want)
{
    if (got == want)
        writeln(format("OK   %s: %s", name, got));
    else
    {
        failed++;
        writeln(format("FAIL %s: got %s, want %s", name, got, want));
    }
}

void checkInt(string name, long got, long want)
{
    check(name, format("%s", got), format("%s", want));
}

unittest
{
    writeln("=== Tests for task 3.3 ===");

    // Известный вектор: сдвиг на 1 превращает abc в bcd.
    check("shift 1 abc", caesarEncrypt("abc", 1), "bcd");
    // Перенос через границу алфавита.
    check("shift 1 XYZ", caesarEncrypt("XYZ", 1), "YZA");
    check("shift 1 xyz", caesarEncrypt("xyz", 1), "yza");
    // Нулевой и кратный 26 сдвиг не меняют текст.
    check("shift 0", caesarEncrypt("Hello!", 0), "Hello!");
    check("shift 26", caesarEncrypt("Hello!", 26), "Hello!");
    // Длинный сдвиг берётся по модулю 26.
    check("shift 27 = 1", caesarEncrypt("abc", 27), "bcd");
    check("shift -1", caesarEncrypt("bcd", -1), "abc");

    // Обратный сдвиг возвращает исходный текст.
    check("decrypt roundtrip", caesarDecrypt(caesarEncrypt("The quick brown fox", 5), 5),
          "The quick brown fox");
    check("decrypt roundtrip sample",
          caesarDecrypt(caesarEncrypt(sampleText(), 7), 7) == sampleText() ? "true" : "false",
          "true");

    // Отрицательный шифр - это расшифровка.
    check("negative is decrypt", caesarEncrypt("bcd", -1), caesarDecrypt("bcd", 1));

    // Сдвиг нормализуется по модулю 26.
    checkInt("normalized 27", normalizedShift(27), 1);
    checkInt("normalized -3", normalizedShift(-3), 23);
    checkInt("normalized -26", normalizedShift(-26), 0);

    // Цифры, пробелы, знаки и не-ASCII не меняются.
    check("digits unchanged", caesarEncrypt("abc 123!?", 4), "efg 123!?");
    check("non-latin unchanged", caesarEncrypt("привет мир", 10), "привет мир");

    // Число строк в разных видах текста.
    checkInt("countLines empty", countLines(""), 0);
    checkInt("countLines two", countLines("a\nb\n"), 2);
    checkInt("countLines no final newline", countLines("a\nb"), 2);
    checkInt("countLines sample", countLines(sampleText()), 4);

    // Образец шифруется и расшифровывается без потерь, длина сохраняется.
    auto encrypted = caesarEncrypt(sampleText(), 3);
    checkInt("encrypted length", encrypted.length, sampleText().length);
    check("encrypted differs", encrypted != sampleText() ? "true" : "false", "true");
    check("first line changed",
          firstLine(encrypted) != firstLine(sampleText()) ? "true" : "false", "true");

    if (failed == 0)
    {
        writeln("All tests passed");
    }
    else
    {
        writeln(format("%s test(s) FAILED", failed));
        import core.stdc.stdlib : exit;
        exit(1);
    }
}
