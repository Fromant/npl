;;; Тесты к задаче 2.3. Проверяем внутренние функции main.lisp.
;;; Язык: SBCL 2.6.9. Запуск: sbcl --script test_main.lisp

;;; Запрещаем main.lisp вызывать main при загрузке.
(defparameter *run-main-on-load* nil)
(load "main.lisp")

(defvar *failed* 0)

;;; Проверка одного условия: печатаем OK или FAIL и считаем провалы.
(defun check (name got want)
  (if (equal got want)
      (format t "OK   ~a: ~a~%" name got)
      (progn
        (incf *failed*)
        (format t "FAIL ~a: got ~a, want ~a~%" name got want))))

(format t "=== Tests for task 2.3 ===~%")

;;; Порядок обхода ациклического графа из вершины 1.
(check "acyclic order from 1"
       (depth-first-order *acyclic-graph* 1)
       '(1 2 4 5 3 6))

;;; Обход из другой вершины.
(check "acyclic order from 3"
       (depth-first-order *acyclic-graph* 3)
       '(3 6))

(check "leaf order from 4"
       (depth-first-order *acyclic-graph* 4)
       '(4))

;;; Несуществующая стартовая вершина: обход без ошибок, причина - вершина без соседей.
(check "unknown start"
       (depth-first-order *acyclic-graph* 99)
       '(99))

;;; Повторов нет и на обычном, и на циклическом графе.
(check "acyclic no repeats"
       (has-no-repeats (depth-first-order *acyclic-graph* 1))
       t)

(let ((cyclic-order (depth-first-order *cyclic-graph* 1)))
  (check "cyclic no repeats" (has-no-repeats cyclic-order) t)
  (check "cyclic visits at least 3" (>= (visited-count cyclic-order) 3) t)
  (check "cyclic visits each at most once"
         (= (visited-count cyclic-order)
            (visited-count (remove-duplicates cyclic-order)))
         t)
  (check "cyclic starts at 1" (first cyclic-order) 1))

;;; На циклическом графе встречается ребро 6 -> 1, а 6 в обходе есть.
(let ((cyclic-order (depth-first-order *cyclic-graph* 1)))
  (check "cyclic reaches 6" (not (null (member 6 cyclic-order))) t))

(if (= *failed* 0)
    (progn
      (format t "All tests passed~%")
      (sb-ext:exit :code 0))
    (progn
      (format t "Failed tests: ~a~%" *failed*)
      (sb-ext:exit :code 1)))