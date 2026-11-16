# Задача 3.2. Поиск и замена в файле

## Назначение

Программа читает входной файл, заменяет в нём все вхождения искомой подстроки - буквально,
без шаблонов Lua, - и записывает результат в выходной файл. В конце выводятся число
выполненных замен и число прочитанных строк. Пустая искомая подстрока и отсутствие
совпадений обрабатываются отдельно; если входного файла нет, программа сама создаёт его
с образцом текста.

## Язык и запуск

- Язык: Lua 5.5
- Файл: `main.lua`
- Запуск с подсказками (Enter принимает значения по умолчанию):

```
lua55 main.lua
```

- Или сразу с аргументами: что искать, чем заменить, входной файл, выходной файл:

```
lua55 main.lua two 2 input.txt output.txt
```

## Пример вывода

```
=== Task 3.2: search and replace in a file ===
Text to find [two]: Replace with [2]: Input file [input.txt]: Output file [output.txt]: Sample input file created: input.txt
Find: two
Replace with: 2
Input file: input.txt
Lines read: 5
Replacements: 5
Output file: output.txt
Check passed: true
```

В образце входного файла пять строк, подстрока `two` встретилась пять раз - все замены
учтены в `Replacements: 5`. `Check passed: true` означает, что в перечитанном выходном
файле не осталось ни одной искомой подстроки и он совпал с результатом замены. Приглашения
в примере видны в одну строку, потому что ввод подан не построчно с клавиатуры; при ручном
вводе после каждого приглашения нажимается Enter.

## Тесты

Файл `test_main.lua` подключает `main.lua` через `dofile` (программа при этом не запускается:
`main()` вызывается только при прямом запуске `main.lua`) и проверяет внутренние функции:
замены, отсутствие совпадений, пустой искомый фрагмент, точечные литералы в шаблонном
случае, специальные символы в замене, подсчёт строк и работу с образцом файла.

```
lua55 test_main.lua
```

```
=== Tests for task 3.2 ===
OK   replace count: 5
OK   replace status: ok
OK   replace result: one 2 three
2 again
2 2 2

OK   no match count: 0
OK   no match status: none
OK   no match text: alpha
beta

OK   empty pattern count: 0
OK   empty pattern status: empty
OK   empty pattern text: alpha
OK   delete count: 2
OK   delete result: abc
OK   literal dot count: 1
OK   literal dot result: a!b 100% done
OK   literal percent count: 1
OK   literal percent result: 100pct done
OK   percent in repl: 100%b
OK   pairwise count: 2
OK   pairwise result: bb
OK   count_lines empty: 0
OK   count_lines two: 2
OK   count_lines no final newline: 2
OK   count_lines one empty: 1
OK   count_lines sample: 5
OK   sample lines: 5
OK   sample two hits: 5
All tests passed
```

Тест возвращает код 0, если все проверки прошли, и 1, если есть провалы.
