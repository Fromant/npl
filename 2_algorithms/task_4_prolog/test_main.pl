%% Тесты к задаче 2.4. Проверяем внутренние предикаты main.pl.
%% Запуск: swipl -g run_tests -t halt test_main.pl

:- consult('main.pl').

%% Проверка одного условия: печатаем OK или FAIL и считаем провалы.
check(Name, Goal) :-
    (   call(Goal)
    ->  format("OK   ~w~n", [Name])
    ;   format("FAIL ~w~n", [Name]),
        nb_getval(failed, Count),
        Count1 is Count + 1,
        nb_setval(failed, Count1)
    ).

run_tests :-
    nb_setval(failed, 0),
    format("=== Tests for task 2.4 ===~n"),
    graph(acyclic, AGraph),
    graph(cyclic, CGraph),

    %% В графе без цикла цикл не находится.
    check("acyclic graph has no cycle", \+ find_cycle(AGraph, _)),

    %% В циклическом графе цикл находится.
    check("cyclic graph has a cycle", find_cycle(CGraph, _)),

    %% Найденный цикл замкнут: начинается и заканчивается одной вершиной.
    find_cycle(CGraph, Cycle),
    check("cycle is a closed route",
          (Cycle = [Head|Tail], last(Tail, Head))),
    check("cycle has at least one edge",
          (length(Cycle, Length), Length >= 2)),
    check("cycle is a simple route",
          (Cycle = [_|Middle], sort(Middle, SortedMiddle),
           length(Middle, 3), length(SortedMiddle, 3))),

    %% В цикле [1,3,6,1] ровно три разных вершины из шести.
    check("cycle length is three edges", (length(Cycle, 4))),

    %% path_back строит обратный маршрут из вершины 3 в вершину 1.
    check("path_back 3 back to 1",
          (path_back(CGraph, 1, 3, [1], RestPath), RestPath = [3, 6])),

    %% В ациклическом графе из вершины 3 нет пути назад в 1.
    check("no path back in acyclic graph",
          \+ path_back(AGraph, 1, 3, [1], _RestPath)),

    %% Вершин в графе шесть: 1..6.
    check("six vertices in graph",
          (findall(Vertex, vertex(AGraph, Vertex), Vertices),
           sort(Vertices, Sorted),
           Sorted = [1, 2, 3, 4, 5, 6])),

    nb_getval(failed, N),
    (   N =:= 0
    ->  format("All tests passed~n"),
        halt(0)
    ;   format("Failed tests: ~w~n", [N]),
        halt(1)
    ).