%% Задача 2.4. Тема "Алгоритмические задачи".
%% Рекурсивный поиск цикла в ориентированном графе из шести вершин.
%% Программа работает и с графом без циклов: тогда печатается сообщение "нет цикла".
%% Язык: SWI-Prolog 10.1.16. Запуск: swipl -g main -t halt main.pl

%% Шаг 1. Граф из шести вершин без циклов.
graph(acyclic, [1-2, 1-3, 2-4, 2-5, 3-6]).

%% Шаг 2. Тот же граф, но добавлено ребро 6 -> 1: появляется цикл 1-3-6-1.
graph(cyclic, [1-2, 1-3, 2-4, 2-5, 3-6, 6-1]).

%% Шаг 3. Ребро графа. Рёбра храним как пары From-To.
edge(Graph, From, To) :- member(From-To, Graph).

%% Шаг 4. Вершины графа: те, что встречаются в концах рёбер.
vertex(Graph, Vertex) :- edge(Graph, Vertex, _).
vertex(Graph, Vertex) :- edge(Graph, _, Vertex).

%% Шаг 5. Рекурсивный поиск пути обратно в стартовую вершину.
%% Path - это маршрут от Current (первая вершина после старта) до вершины,
%% из которой есть ребро в Start. Seen накапливает пройденные вершины и
%% не даёт проходить по ним повторно.
path_back(Graph, Start, Current, _Seen, [Current]) :-
    edge(Graph, Current, Start),
    Current \= Start.
path_back(Graph, Start, Current, Seen, [Current|Rest]) :-
    edge(Graph, Current, Next),
    Next \= Start,
    \+ member(Next, Seen),
    path_back(Graph, Start, Next, [Next|Seen], Rest).

%% Шаг 6. Цикл: из старта делаем один ход, затем возвращаемся в старт.
%% В выводе Cycle начинает и заканчивается одной и той же вершиной.
find_cycle(Graph, Cycle) :-
    vertex(Graph, Start),
    edge(Graph, Start, Next),
    path_back(Graph, Start, Next, [Start], Rest),
    append([Start|Rest], [Start], Cycle),
    !.

%% Шаг 7. Проверка одного графа: печатаем цикл или "нет цикла" и вердикт.
check_graph(Name, ExpectCycle) :-
    graph(Name, Edges),
    format("Graph ~w, edges: ~w~n", [Name, Edges]),
    (   find_cycle(Edges, Cycle)
    ->  format("  Cycle found: ~w~n", [Cycle]),
        HasCycle = true
    ;   format("  No cycle found.~n"),
        HasCycle = false
    ),
    (   HasCycle == ExpectCycle
    ->  Check = "passed"
    ;   Check = "FAILED"
    ),
    format("  Cycle flag: ~w, check ~w~n", [HasCycle, Check]).

main :-
    format("=== Task 2.4: cycle search in a graph ===~n"),
    check_graph(acyclic, false),
    check_graph(cyclic, true),
    halt.