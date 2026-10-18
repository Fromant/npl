;;; Задача 2.3. Тема "Алгоритмические задачи".
;;; Рекурсивный обход графа в глубину из первой вершины.
;;; Граф задан списком (вершина . список-соседей). Уже посещённые вершины
;;; повторно не обходятся, поэтому обход завершается и на графе с циклом.
;;; Язык: SBCL 2.6.9 (Common Lisp). Запуск: sbcl --script main.lisp

;;; Шаг 1. Граф из шести вершин без циклов.
(defparameter *acyclic-graph*
  '((1 . (2 3))
    (2 . (4 5))
    (3 . (6))
    (4 . nil)
    (5 . nil)
    (6 . nil)))

;;; Шаг 2. Тот же граф, но добавлено ребро 6 -> 1: появляется цикл 1-3-6-1.
(defparameter *cyclic-graph*
  '((1 . (2 3))
    (2 . (4 5))
    (3 . (6))
    (4 . nil)
    (5 . nil)
    (6 . (1))))

;;; Шаг 3. Рекурсивный обход в глубину. Возвращает порядок посещения вершин.
(defun depth-first-order (graph start)
  (let ((visited '())
        (order '()))
    (labels ((visit (vertex)
               (unless (member vertex visited)
                 (push vertex visited)
                 (setf order (append order (list vertex)))
                 (dolist (neighbour (cdr (assoc vertex graph)))
                   (visit neighbour)))))
      (visit start))
    order))

;;; Шаг 4. Сколько вершин посетили и нет ли повторов.
(defun visited-count (order)
  (length order))

(defun has-no-repeats (order)
  (= (length order) (length (remove-duplicates order))))

(defun main ()
  (format t "=== Task 2.3: depth-first graph traversal ===~%")
  (format t "Acyclic graph: ~a~%" *acyclic-graph*)
  (let ((order (depth-first-order *acyclic-graph* 1)))
    (format t "DFS order:     ~a~%" order)
    (format t "Visited count: ~a of 6 vertices~%" (visited-count order))
    (format t "No repeats:    ~a~%" (has-no-repeats order)))
  (format t "Cyclic graph:  ~a~%" *cyclic-graph*)
  (let ((order (depth-first-order *cyclic-graph* 1)))
    (format t "DFS order:     ~a~%" order)
    (format t "No repeats:    ~a~%" (has-no-repeats order))
    (format t "Traversal finished: t~%")))

;;; При обычном запуске main вызывается сразу. Тест перед загрузкой файла
;;; связывает *run-main-on-load* со значением NIL, и вызов main пропускается.
(defvar *run-main-on-load* t)
(when *run-main-on-load*
  (main))