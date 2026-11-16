-- Тесты к задаче 3.2: проверяем внутренние функции main.lua.
-- Язык: Lua 5.5. Запуск: lua55 test_main.lua

-- main.lua подключается как модуль: защита в конце файла не даёт
-- запуститься основной программе, тесты сами вызывают нужные функции.
dofile("main.lua")

local failed = 0
print("=== Tests for task 3.2 ===")

-- Сравнивает полученное с ожидаемым: печатает OK или FAIL.
local function check(name, got, want)
    if got == want then
        print(string.format("OK   %s: %s", name, tostring(got)))
    else
        failed = failed + 1
        print(string.format("FAIL %s: got %s, want %s",
            name, tostring(got), tostring(want)))
    end
end

-- Обычная замена: подстрока встречается несколько раз.
local text = "one two three\ntwo again\ntwo two two\n"
local result, count, status = replace_all(text, "two", "2")
check("replace count", count, 5)
check("replace status", status, "ok")
check("replace result", result, "one 2 three\n2 again\n2 2 2\n")

-- Совпадений нет: текст не меняется, статус "none".
result, count, status = replace_all("alpha\nbeta\n", "zzz", "x")
check("no match count", count, 0)
check("no match status", status, "none")
check("no match text", result, "alpha\nbeta\n")

-- Пустая искомая подстрока обрабатывается отдельно.
result, count, status = replace_all("alpha", "", "x")
check("empty pattern count", count, 0)
check("empty pattern status", status, "empty")
check("empty pattern text", result, "alpha")

-- Подстрока замены может быть пустой - это удаление.
result, count, status = replace_all("a-b-c", "-", "")
check("delete count", count, 2)
check("delete result", result, "abc")

-- Спецсимволы шаблонов ищутся буквально, а не как шаблон.
result, count, status = replace_all("a.b 100% done", ".", "!")
check("literal dot count", count, 1)
check("literal dot result", result, "a!b 100% done")
result, count, status = replace_all("100% done", "%", "pct")
check("literal percent count", count, 1)
check("literal percent result", result, "100pct done")

-- Подстрока замены с "%" не интерпретируется как специальная.
result, count, status = replace_all("ab", "a", "100%")
check("percent in repl", result, "100%b")

-- Последовательные и перекрывающиеся вхождения не теряются.
result, count, status = replace_all("aaaa", "aa", "b")
check("pairwise count", count, 2)
check("pairwise result", result, "bb")

-- Число строк в разных видах текста.
check("count_lines empty", count_lines(""), 0)
check("count_lines two", count_lines("a\nb\n"), 2)
check("count_lines no final newline", count_lines("a\nb"), 2)
check("count_lines one empty", count_lines("\n"), 1)
check("count_lines sample", count_lines(sample_text()), 5)

-- Образец содержит пять строк и слово two встречается в четырёх из них.
local sample = sample_text()
local _, sample_count, _ = replace_all(sample, "two", "")
check("sample lines", count_lines(sample), 5)
check("sample two hits", sample_count, 5)

if failed == 0 then
    print("All tests passed")
    os.exit(0)
end
print(string.format("%d test(s) FAILED", failed))
os.exit(1)
