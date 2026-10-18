#lang racket

;; Задача 2.2. Тема "Алгоритмические задачи".
;; Рекурсивный бинарный поиск в отсортированном массиве.
;; На каждом шаге печатается, какая середина проверяется и в какую половину
;; продолжается поиск. В конце - результат поиска и число выполненных шагов.
;; Язык: Racket 9.3 (диалект Scheme). Запуск: racket main.rkt

(provide sorted-array binary-search)

(define sorted-array (vector 2 5 8 12 16 23 38 56 72 91))

;; Бинарный поиск. Возвращает индекс числа или -1, если его нет,
;; и число проверенных середин. Аргумент verbose=#f подавляет печать - его
;; используют тесты, чтобы не засорять вывод.
(define (binary-search vec target [verbose #t])
  (let loop ([low 0]
             [high (sub1 (vector-length vec))]
             [probes 0])
    (cond
      [(> low high)
       (when verbose
         (printf "  empty range, ~a is not in the array\n" target))
       (values -1 probes)]
      [else
       (define middle (quotient (+ low high) 2))
       (define value (vector-ref vec middle))
       (define probe (add1 probes))
       (when verbose
         (printf "step ~a: check middle index ~a, value ~a\n" probe middle value))
       (cond
         [(= value target)
          (when verbose
            (printf "  found ~a at index ~a\n" target middle))
          (values middle probe)]
         [(< target value)
          (when verbose
            (printf "  ~a < ~a, continue in the left half\n" target value))
          (loop low (sub1 middle) probe)]
         [else
          (when verbose
            (printf "  ~a > ~a, continue in the right half\n" target value))
          (loop (add1 middle) high probe)])])))

(define (main)
  (printf "=== Task 2.2: binary search in a sorted array ===\n")
  (printf "Array: ~a\n" sorted-array)
  (printf "Enter a number to search: ")
  (flush-output)
  (define input (read))
  (cond
    [(eof-object? input) (printf "No number entered.\n")]
    [(not (integer? input)) (printf "Please enter an integer.\n")]
    [else
     (define-values (index probes) (binary-search sorted-array input))
     (cond
       [(= index -1)
        (printf "Result: ~a is not in the array (~a probes)\n" input probes)
        (printf "Check passed: true\n")]
       [else
        (printf "Result: ~a found at index ~a (~a probes)\n" input index probes)
        (printf "Check passed: ~a\n" (= (vector-ref sorted-array index) input))])]))

;; При загрузке как модуля тестами main() не вызывается - вызывается
;; только когда файл запускают как программу.
(module+ main
  (main))