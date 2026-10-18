-- Тесты к задаче 2.1. Проверяем внутренние функции main.hs.
-- Язык: GHC 9.6.7 (Haskell).
-- Сборка и запуск:
--   ghc -o test_main -main-is TestMain.runTests test_main.hs main.hs
--   test_main

module TestMain where

import Main
import Data.List (sort)
import Data.IORef

-- Проверка одного условия: печатаем OK или FAIL и считаем провалы.
check :: IORef Int -> String -> Bool -> IO ()
check failedRef name condition =
    if condition
        then putStrLn ("OK   " ++ name)
        else do
            modifyIORef' failedRef (+ 1)
            putStrLn ("FAIL " ++ name)

-- Списки для проверки: пустой, один элемент, обратный порядок, повторы, отрицательные.
sampleLists :: [[Int]]
sampleLists = [[], [7], [2, 1], [5, 4, 3, 2, 1], [1, 2, 3, 4, 5], [3, 3, 3], [-1, -2, -3], [0, -5, 3, -5]]

runTests :: IO ()
runTests = do
    putStrLn "=== Tests for task 2.1 ==="
    failedRef <- newIORef 0

    -- Слияние двух отсортированных списков.
    check failedRef "merge [] [1,2]" (merge [] [1, 2] == [1, 2])
    check failedRef "merge [1,3] []" (merge [1, 3] [] == [1, 3])
    check failedRef "merge [1,3] [2,4]" (merge [1, 3] [2, 4] == [1, 2, 3, 4])
    check failedRef "merge keeps duplicates" (merge [1, 2, 2] [2] == [1, 2, 2, 2])
    check failedRef "merge keeps length" (length (merge [1, 2, 3] [4, 5]) == 5)

    -- Сортировка на маленьких списках.
    check failedRef "mergeSort []" (fst (mergeSort []) == ([] :: [Int]))
    check failedRef "mergeSort [7]" (fst (mergeSort [7]) == [7])
    check failedRef "mergeSort [3,1,2]" (fst (mergeSort [3, 1, 2]) == [1, 2, 3])

    -- Сортировка совпадает с библиотечной на наборе разных списков.
    check failedRef "all lists equal library sort"
        (all (\numbers -> fst (mergeSort numbers) == sort numbers) sampleLists)

    -- Длина сохраняется.
    check failedRef "all lengths preserved"
        (all (\numbers -> length (fst (mergeSort numbers)) == length numbers) sampleLists)

    -- Число слияний равно n-1 для непустого списка.
    check failedRef "merges = length - 1"
        (all (\numbers -> mergeCount numbers == max 0 (length numbers - 1)) sampleLists)

    -- Конкретный пример из main.
    let (sortedSample, merges) = mergeSort [38, 27, 43, 3, 9, 82, 10, 1, 55, -4, 27, 0]
    check failedRef "sample equals library sort"
        (sortedSample == sort [38, 27, 43, 3, 9, 82, 10, 1, 55, -4, 27, 0])
    check failedRef "sample merges = 11" (merges == 11)

    failedCount <- readIORef failedRef
    if failedCount == 0
        then putStrLn "All tests passed"
        else putStrLn ("Failed tests: " ++ show failedCount)
