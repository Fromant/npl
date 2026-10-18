# Задача 2.2. Бинарный поиск с печатью шагов

## Назначение

Пользователь вводит число, программа ищет его в отсортированном массиве рекурсивным
бинарным поиском. На каждом шаге в консоль выводится, какая середина массива
проверяется и в какую половину продолжается поиск. В конце - результат поиска и число
выполненных шагов.

## Язык и запуск

- Язык: Scheme (Racket 9.3)
- Файл: `main.rkt`
- Запуск:

```
racket main.rkt
```

После запуска программа просит ввести число. Нечисловой ввод и отсутствие числа в
массиве обрабатываются отдельно.

## Пример вывода

Поиск числа 72 (три проверки середины):

```
=== Task 2.2: binary search in a sorted array ===
Array: #(2 5 8 12 16 23 38 56 72 91)
Enter a number to search: step 1: check middle index 4, value 16
  72 > 16, continue in the right half
step 2: check middle index 7, value 56
  72 > 56, continue in the right half
step 3: check middle index 8, value 72
  found 72 at index 8
Result: 72 found at index 8 (3 probes)
Check passed: #t
```

Поиск отсутствующего числа 40 (поиск доходит до пустого отрезка):

```
=== Task 2.2: binary search in a sorted array ===
Array: #(2 5 8 12 16 23 38 56 72 91)
Enter a number to search: step 1: check middle index 4, value 16
  40 > 16, continue in the right half
step 2: check middle index 7, value 56
  40 < 56, continue in the left half
step 3: check middle index 5, value 23
  40 > 23, continue in the right half
step 4: check middle index 6, value 38
  40 > 38, continue in the right half
  empty range, 40 is not in the array
Result: 40 is not in the array (4 probes)
Check passed: true
```

## Тесты

Файл `test_main.rkt` подгружает `main.rkt` и проверяет функцию `binary-search` без
печати шагов: индекс найденного числа, число шагов для разных позиций, отсутствующее
число, пустой и одноэлементный массив.

```
racket test_main.rkt
```

```
=== Tests for task 2.2 ===
  (tests run without step printing)
OK   find 5 at index 1: (1 2)
OK   find 16 at index 4: (4 1)
OK   find 91 at index 9: (9 4)
OK   find 2 at index 0: (0 3)
OK   find 0 => not found: (-1 #t)
OK   find 99 => not found: (-1 #t)
OK   empty array not found: (-1 0)
OK   single element found: (0 1)
OK   probes consistent: #t
All tests passed
```

Тест возвращает код 0, если все проверки прошли, и 1, если есть провалы.