# Задача 3.1. Поиск строк по подстроке (grep)

## Назначение

Программа читает входной текстовый файл построчно и записывает в выходной файл только те
строки, где встретилось искомое слово. В конце выводятся число найденных совпадений и число
прочитанных строк. Пустое слово не считается совпадением — так же, как в настоящем grep
без шаблонов. Если входного файла нет, программа сама создаёт его с образцом текста.

## Язык и запуск

- Язык: Perl 5.42.3
- Файл: `main.pl`
- Запуск с подсказками (Enter принимает значение по умолчанию):

```
perl main.pl
```

- Или сразу с аргументами: слово, входной файл, выходной файл:

```
perl main.pl world input.txt output.txt
```

## Пример вывода

```
=== Task 3.1: grep-like line search ===
Pattern to search [world]: Input file [input.txt]: Output file [output.txt]: Sample input file created: input.txt
Pattern: world
Input file: input.txt
Lines read: 7
Matching lines: 3
Output file: output.txt
Check passed: true
```

В образце входного файла семь строк, слово `world` встретилось в трёх из них — ровно три
строки попадают в `output.txt`. `Check passed: true` означает, что перечитанный выходной
файл совпал с найденными строками. Приглашения в примере видны в одну строку, потому что
ввод подан не построчно с клавиатуры; при ручном вводе после каждого приглашения нажимается
Enter.

## Тесты

Файл `test_main.pl` подключает `main.pl` (программа при этом не запускается: `main() unless
caller`) и проверяет внутренние функции: grep на разных текстах, текст с двумя совпадениями
в одной строке, отсутствие совпадений, пустое слово, текст без финального перевода строки
и полный проход через файлы.

```
perl test_main.pl
```

```
=== Tests for task 3.1 ===
OK   beta matches lines: 2
OK   beta lines read: 3
OK   beta first line: beta
OK   two hits in one line: 1
OK   no match count: 0
OK   no match lines: 0
OK   no match read: 2
OK   empty text lines: 0
OK   empty text match: 0
OK   empty pattern count: 0
OK   no trailing newline: 1
OK   no trailing newline lines: 1
OK   sample matches: 3
OK   sample lines: 7
OK   file round-trip lines: 3
OK   file round-trip match: 2
OK   file round-trip text: keep me
keep me too

All tests passed
```

Тест возвращает код 0, если все проверки прошли, и 1, если есть провалы.
