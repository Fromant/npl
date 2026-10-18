# Задача 2.4. Поиск цикла в графе

## Назначение

Для графа из шести вершин (того же, что в задаче 2.3) программа рекурсивно ищет
замкнутый маршрут и выводит вершины найденного цикла. Графы заданы списками рёбер
`From-To`. Если в граф добавить ребро так, чтобы появился цикл, программа находит его;
для графа без циклов печатается сообщение, что цикл не найден.

## Язык и запуск

- Язык: Prolog, SWI-Prolog 10.1.16
- Файл: `main.pl`
- Запуск:

```
swipl -g main -t halt main.pl
```

## Пример вывода

```
=== Task 2.4: cycle search in a graph ===
Graph acyclic, edges: [1-2,1-3,2-4,2-5,3-6]
  No cycle found.
  Cycle flag: false, check passed
Graph cyclic, edges: [1-2,1-3,2-4,2-5,3-6,6-1]
  Cycle found: [1,3,6,1]
  Cycle flag: true, check passed
```

В графе без цикла программа перебирает все возможные маршруты и убеждается, что в
стартовую вершину вернуться нельзя. В графе с добавленным ребром `6 -> 1` находится
цикл `1 -> 3 -> 6 -> 1`: список вершин цикла начинается и заканчивается одной и той же
вершиной.

## Тесты

Файл `test_main.pl` подгружает `main.pl` и проверяет внутренние предикаты: отсутствие
цикла в графе без циклов, наличие цикла в изменённом графе, замкнутость и простоту
найденного маршрута, построение обратного пути `path_back` и то, что вершин в графе
шесть.

```
swipl -g run_tests -t halt test_main.pl
```

```
=== Tests for task 2.4 ===
OK   acyclic graph has no cycle
OK   cyclic graph has a cycle
OK   cycle is a closed route
OK   cycle has at least one edge
OK   cycle is a simple route
OK   cycle length is three edges
OK   path_back 3 back to 1
OK   no path back in acyclic graph
OK   six vertices in graph
All tests passed
```

Тест возвращает код 0, если все проверки прошли, и 1, если есть провалы.