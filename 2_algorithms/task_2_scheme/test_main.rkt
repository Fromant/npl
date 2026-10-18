#lang racket

;; Тесты к задаче 2.2. Проверяем внутренние функции main.rkt.
;; Язык: Racket 9.3. Запуск: racket test_main.rkt

(require "main.rkt")

(define failures 0)

;; Проверка одного условия: печатаем OK или FAIL и считаем провалы.
(define (check name got want)
  (if (equal? got want)
      (printf "OK   ~a: ~a\n" name got)
      (begin
        (set! failures (add1 failures))
        (printf "FAIL ~a: got ~a, want ~a\n" name got want))))

(printf "=== Tests for task 2.2 ===\n")
(printf "  (tests run without step printing)\n")

;; Поиск без печати шагов: третий аргумент #f.
;; Индексы в массиве (2 5 8 12 16 23 38 56 72 91).
(define-values (ind5 probes5) (binary-search sorted-array 5 #f))
(check "find 5 at index 1" (list ind5 probes5) '(1 2))

(define-values (ind16 probes16) (binary-search sorted-array 16 #f))
(check "find 16 at index 4" (list ind16 probes16) '(4 1))

(define-values (ind91 probes91) (binary-search sorted-array 91 #f))
(check "find 91 at index 9" (list ind91 probes91) '(9 4))

(define-values (ind2 probes2) (binary-search sorted-array 2 #f))
(check "find 2 at index 0" (list ind2 probes2) '(0 3))

;; Отсутствующее число: индекс -1, шаги > 0.
(define-values (ind0 probes0) (binary-search sorted-array 0 #f))
(check "find 0 => not found" (list ind0 (>= probes0 1)) '(-1 #t))

(define-values (ind99 probes99) (binary-search sorted-array 99 #f))
(check "find 99 => not found" (list ind99 (>= probes99 1)) '(-1 #t))

;; Пустой массив: сразу -1, ноль шагов.
(define-values (indEmpty probesEmpty) (binary-search (vector) 1 #f))
(check "empty array not found" (list indEmpty probesEmpty) '(-1 0))

;; Один элемент.
(define-values (indOne probesOne) (binary-search (vector 7) 7 #f))
(check "single element found" (list indOne probesOne) '(0 1))

;; Для любого найденного числа индекс и шаги не противоречат друг другу.
(define (probes-consistency)
  (for/and ([value '(2 5 8 12 16 23 38 56 72 91 1 40)])
    (define-values (index probes) (binary-search sorted-array value #f))
    (and (or (< index 0) (= (vector-ref sorted-array index) value))
         (>= probes 1))))
(check "probes consistent" (probes-consistency) #t)

(if (= failures 0)
    (printf "All tests passed\n")
    (printf "Failed tests: ~a\n" failures))
(exit (if (= failures 0) 0 1))