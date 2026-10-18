# Задача 2.1. Сортировка слиянием

## Назначение

Программа сортирует список чисел методом слияния: список делится пополам, половины
сортируются рекурсивно, затем сливаются в один отсортированный список. В консоль
выводятся исходный список, отсортированный результат и число выполненных слияний.

## Язык и запуск

- Язык: Haskell, GHC 9.6.7
- Файл: `main.hs`
- Запуск:

```
runghc main.hs
```

## Пример вывода

```
=== Task 2.1: merge sort ===
Source list:  [38,27,43,3,9,82,10,1,55,-4,27,0]
Sorted list:  [-4,0,1,3,9,10,27,27,38,43,55,82]
Merges done:  11
Library sort: [-4,0,1,3,9,10,27,27,38,43,55,82]
Same result:  True
Same length:  True
```

Результат стабилен: для списка из 12 чисел выполняется ровно 11 слияний (по одному на
каждый узел дерева рекурсии). Строка `Library sort` - проверка библиотечной функцией
`Data.List.sort`, совпадение с ней говорит, что сортировка верная.

## Тесты

Файл `test_main.hs` собирается вместе с `main.hs` и проверяет внутренние функции:
слияние двух отсортированных списков, сортировку на наборе разных списков, сохранение
длины, число слияний и конкретный пример из `main.hs`.

```
ghc -o test_main -main-is TestMain.runTests test_main.hs main.hs
test_main
```

```
=== Tests for task 2.1 ===
OK   merge [] [1,2]
OK   merge [1,3] []
OK   merge [1,3] [2,4]
OK   merge keeps duplicates
OK   merge keeps length
OK   mergeSort []
OK   mergeSort [7]
OK   mergeSort [3,1,2]
OK   all lists equal library sort
OK   all lengths preserved
OK   merges = length - 1
OK   sample equals library sort
OK   sample merges = 11
All tests passed
```

Для списка из одного элемента и пустого списка слияний ноль, для остальных списков
число слияний равно длине списка минус один.