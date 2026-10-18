-- Задача 2.1. Тема "Алгоритмические задачи".
-- Сортировка слиянием: список делится пополам, половины сортируются рекурсивно,
-- затем сливаются в один отсортированный список.
-- Язык: GHC 9.6.7 (Haskell). Запуск: runghc main.hs

module Main where

import Data.List (sort)

-- Шаг 1. Слияние двух уже отсортированных списков в один.
-- Сравниваем головы и берём меньшую, пока один из списков не кончится.
merge :: [Int] -> [Int] -> [Int]
merge [] ys = ys
merge xs [] = xs
merge xs@(x : xsRest) ys@(y : ysRest)
  | x <= y = x : merge xsRest ys
  | otherwise = y : merge xs ysRest

-- Шаг 2. Рекурсивная сортировка слиянием.
-- Возвращаем отсортированный список и число слияний:
-- каждое слияние - это один узел дерева рекурсии.
mergeSort :: [Int] -> ([Int], Int)
mergeSort [] = ([], 0)
mergeSort [single] = ([single], 0)
mergeSort numbers =
  let middle = length numbers `div` 2
      (leftPart, rightPart) = splitAt middle numbers
      (sortedLeft, leftMerges) = mergeSort leftPart
      (sortedRight, rightMerges) = mergeSort rightPart
   in (merge sortedLeft sortedRight, leftMerges + rightMerges + 1)

-- Шаг 3. Число слияний без самого списка.
mergeCount :: [Int] -> Int
mergeCount = snd . mergeSort

-- Шаг 4. Список для показа: есть повторы, отрицательные числа и ноль.
sampleNumbers :: [Int]
sampleNumbers = [38, 27, 43, 3, 9, 82, 10, 1, 55, -4, 27, 0]

main :: IO ()
main = do
  putStrLn "=== Task 2.1: merge sort ==="
  putStrLn ("eSourc list:  " ++ show sampleNumbers)
  let (sortedNumbers, merges) = mergeSort sampleNumbers
  putStrLn ("Sorted list:  " ++ show sortedNumbers)
  putStrLn ("Merges done:  " ++ show merges)
  putStrLn ("Library sort: " ++ show (sort sampleNumbers))
  putStrLn ("Same result:  " ++ show (sortedNumbers == sort sampleNumbers))
  putStrLn ("Same length:  " ++ show (length sortedNumbers == length sampleNumbers))
