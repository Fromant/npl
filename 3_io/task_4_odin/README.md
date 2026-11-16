# Задача 3.4. Список покупок в текстовом файле

## Назначение

Консольное приложение со списком покупок: команды добавления позиции, показа списка,
удаления позиции и выхода. Список хранится в файле `shopping_list.txt` между запусками:
при старте файл читается, после каждого изменения список сохраняется заново. Ошибочный
ввод не приводит к аварийному завершению: неизвестная команда, не-число вместо номера,
номер вне списка и пустое имя позиции дают сообщение об ошибке и возврат в меню. Конец
ввода (закрытие канала, Ctrl+Z) тоже завершает работу штатно.

## Язык и запуск

- Язык: ODIN dev-2026-09-nightly
- Файлы: `main.odin`, `test_main.odin`
- Запуск:

```
odin run . -no-crt -no-thread-local -linker:lld -ignore-vs-search -extra-linker-flags:"/LIBPATH:C:\Users\user\langs\odin-libs"
```

Флаги объясняются так: `-no-crt` — линковка без CRT MSVC (в локальной сборке Odin этот
путь не настроен из коробки), `-no-thread-local` — обязателен при `-no-crt`,
`-linker:lld -ignore-vs-search` — линковка через lld без поиска Visual Studio, а
`/LIBPATH:` указывает каталог с импорт-библиотеками системных DLL (kernel32, bcrypt,
ntdll).

## Пример вывода

Первый запуск: файла ещё нет, позиция добавляется, список показывается, ошибка ввода
обрабатывается, программа выходит по команде 4:

```
No list file yet, starting with an empty list
--- Shopping list menu ---
1) add item
2) show list
3) remove item
4) quit
Item name: Added: bread
--- Shopping list menu ---
1) add item
2) show list
3) remove item
4) quit
  1. bread
--- Shopping list menu ---
1) add item
2) show list
3) remove item
4) quit
Error: invalid input, type 1..4
--- Shopping list menu ---
1) add item
2) show list
3) remove item
4) quit
Goodbye
```

Второй запуск — список прочитан из файла, переживший перезапуск:

```
Loaded 1 item(s) from shopping_list.txt
--- Shopping list menu ---
1) add item
2) show list
3) remove item
4) quit
  1. bread
--- Shopping list menu ---
1) add item
2) show list
3) remove item
4) quit
Goodbye
```

Приглашения в примерах видны в одну строку, потому что ввод подан не построчно с
клавиатуры; при ручном вводе после каждого приглашения нажимается Enter.

## Тесты

Тесты лежат в `test_main.odin` в том же пакете и проверяют внутренние функции: разбор
команд меню, разбор номера позиции (включая отрицательные и нечисловой ввод), добавление
и отказ от пустых имён, удаление с сохранением порядка, границы диапазона номеров, полный
проход сохранения и чтения списка через файл, пустой список и отсутствие файла.

`core:testing` в этой сборке Odin несовместим с `-no-crt` (требует `core:c/libc`),
поэтому проверки написаны своими средствами в стиле остальных задач репозитория и
запускаются отдельным режимом `main` с флагом `-define:TEST_MODE=true`:

```
odin run . -define:TEST_MODE=true -no-crt -no-thread-local -linker:lld -ignore-vs-search -extra-linker-flags:"/LIBPATH:C:\Users\user\langs\odin-libs"
```

```
=== Tests for task 3.4 ===
OK   command 1 is add: add
OK   command 2 is show: show
OK   command 3 is remove: remove
OK   command 4 is quit: quit
OK   empty command: invalid
OK   unknown command: invalid
OK   out of range command: invalid
OK   command with space: invalid
OK   leading zero command: invalid
OK   parse 3: 3
OK   parse 3 ok: true
OK   parse 12: 12
OK   parse 12 ok: true
OK   parse -5: -5
OK   parse -5 ok: true
OK   parse padded 7: 7
OK   parse padded 7 ok: true
OK   parse abc fails: false
OK   parse empty fails: false
OK   add bread: true
OK   add milk with spaces: true
OK   add tea: true
OK   empty name rejected: false
OK   blank name rejected: false
OK   whitespace name rejected: false
OK   items after adds: 3 item(s)
OK   remove 2 ok: true
OK   remove 2 name: milk
OK   items after remove: 2 item(s)
OK   remove 0 fails: false
OK   remove -1 fails: false
OK   remove 3 out of range fails: false
OK   remove last ok: true
OK   remove last name: tea
OK   remove final item ok: true
OK   remove final item name: bread
OK   list empty at the end: 0
OK   remove from empty fails: false
OK   save list: true
OK   load saved list: true
OK   save/load roundtrip: 3 item(s)
OK   save empty list: true
OK   load empty file: true
OK   empty file items: 0
OK   missing file not ok: false
OK   missing file items: 0
All tests passed
```

Тест возвращает код 0, если все проверки прошли, и 1, если есть провалы.
