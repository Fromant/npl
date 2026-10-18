# Задача 2.3. Обход графа в глубину

## Назначение

В программе задан граф из шести вершин. Программа обходит граф в глубину из первой
вершины и печатает порядок посещения вершин; уже посещённые вершины повторно не
обходятся. Если в граф добавить ребро так, чтобы появился цикл, обход всё равно
завершается - проверка "посетили только один раз" не даёт ходить по кругу.

## Язык и запуск

- Язык: Common Lisp, SBCL 2.6.9
- Файл: `main.lisp`
- Запуск:

```
sbcl --script main.lisp
```

## Пример вывода

```
=== Task 2.3: depth-first graph traversal ===
Acyclic graph: ((1 2 3) (2 4 5) (3 6) (4) (5) (6))
DFS order:     (1 2 4 5 3 6)
Visited count: 6 of 6 vertices
No repeats:    T
Cyclic graph:  ((1 2 3) (2 4 5) (3 6) (4) (5) (6 1))
DFS order:     (1 2 4 5 3 6)
No repeats:    T
Traversal finished: t
```

Обход начинается с вершины 1: сначала спускается в 2, потом в 4 и 5 (из них ходов нет),
возвращается и идёт в 3 и 6. В графе без цикла ребро 6 -> 1 не вызывает повторного
посещения 1, поэтому порядок на циклическом графе тот же, но в конце печатается, что
обход завершился.

## Тесты

Файл `test_main.lisp` перед загрузкой `main.lisp` связывает флаг `*run-main-on-load*`
со значением `NIL`, поэтому `main` не вызывается, а проверяются функции `depth-first-order`
и её помощники: порядок обхода из разных вершин, отсутствие повторов, поведение на
графе с циклом.

```
sbcl --script test_main.lisp
```

```
=== Tests for task 2.3 ===
OK   acyclic order from 1: (1 2 4 5 3 6)
OK   acyclic order from 3: (3 6)
OK   leaf order from 4: (4)
OK   unknown start: (99)
OK   acyclic no repeats: T
OK   cyclic no repeats: T
OK   cyclic visits at least 3: T
OK   cyclic visits each at most once: T
OK   cyclic starts at 1: 1
OK   cyclic reaches 6: T
All tests passed
```

Тест возвращает код 0, если все проверки прошли, и 1, если есть провалы.