% Home Navigation System — Prolog Project

% Models an apartment with rooms, furniture, and an agent
% that can navigate between rooms and interact with objects.
%
% Rooms: living_room, hallway, kitchen, bedroom, bathroom
%
% Usage examples:
%   ?- go_to(tv).
%   ?- describe_room(living_room).
%   ?- shortest_path(hallway, bedroom, Path).
%   ?- pick_up(remote).
%   ?- add_object(lamp, bedroom, 4).

% ─── Static Room Facts ──────────────────────────────────────

room(living_room).
room(hallway).
room(kitchen).
room(bedroom).
room(bathroom).

% ─── Door Connections (undirected) ──────────────────────────

door(living_room, hallway).
door(hallway, kitchen).
door(hallway, bedroom).
door(hallway, bathroom).

connected(X, Y) :- door(X, Y) ; door(Y, X).

% ─── Object Positions: pos(Object, coordinate(Room, Index)) ─

:- dynamic pos/2.
:- dynamic on/2.
:- dynamic at/2.
:- dynamic carrying/2.

pos(sofa,          coordinate(living_room, 1)).
pos(coffee_table,  coordinate(living_room, 2)).
pos(tv,            coordinate(living_room, 3)).
pos(bookshelf,     coordinate(living_room, 5)).

pos(dining_table,  coordinate(kitchen, 1)).
pos(chair,         coordinate(kitchen, 2)).
pos(fridge,        coordinate(kitchen, 4)).

pos(bed,           coordinate(bedroom, 1)).
pos(wardrobe,      coordinate(bedroom, 3)).
pos(nightstand,    coordinate(bedroom, 2)).

pos(sink,          coordinate(bathroom, 1)).
pos(washing_machine, coordinate(bathroom, 3)).

% ─── Stacked Objects: on(Object, Surface) ───────────────────

on(remote,      coffee_table).
on(book,        bookshelf).
on(keys,        dining_table).
on(phone,       nightstand).
on(alarm_clock, nightstand).

% ─── Agent Start Position ───────────────────────────────────

at(agent, hallway).

% ─── Spatial Relations ──────────────────────────────────────

% in(Object, Room) — which room an object is in
in(X, Room) :-
    pos(X, coordinate(Room, _)).
in(X, Room) :-
    on(X, Y),
    in(Y, Room).

% next_to(X, Y) — objects at adjacent indices in the same room
next_to(X, Y) :-
    pos(X, coordinate(Room, Nx)),
    pos(Y, coordinate(Room, Ny)),
    X \= Y,
    1 is abs(Nx - Ny).

% near(X, Y) — objects within 2 positions in the same room
near(X, Y) :-
    pos(X, coordinate(Room, Nx)),
    pos(Y, coordinate(Room, Ny)),
    X \= Y,
    Dist is abs(Nx - Ny),
    Dist =< 2.

% between(X, Y, Z) — X is between Y and Z in the same room
between_objects(X, Y, Z) :-
    pos(X, coordinate(Room, Nx)),
    pos(Y, coordinate(Room, Ny)),
    pos(Z, coordinate(Room, Nz)),
    ( (Ny < Nx, Nx < Nz) ; (Nz < Nx, Nx < Ny) ).

% above(X, Y) — X is directly on top of Y
above(X, Y) :- on(X, Y).

% ─── Dynamic Object Management ──────────────────────────────

% add_object(+Name, +Room, +Position)
add_object(Name, Room, _) :-
    in(Name, Room), !,
    format("Object ~w is already in ~w.~n", [Name, Room]).
add_object(Name, Room, Position) :-
    assertz(pos(Name, coordinate(Room, Position))),
    format("Added ~w to ~w at position ~w.~n", [Name, Room, Position]).

% remove_object(+Name)
remove_object(Name) :-
    \+ pos(Name, _), \+ on(Name, _), \+ on(_, Name), !,
    format("Object ~w not found in the knowledge base.~n", [Name]).
remove_object(Name) :-
    retractall(pos(Name, _)),
    retractall(on(Name, _)),
    retractall(on(_, Name)),
    retractall(carrying(agent, Name)),
    format("Removed ~w and all its spatial relations.~n", [Name]).

% pick_up(+Object) — agent picks up a portable object
pick_up(Object) :-
    carrying(agent, Object), !,
    format("Already carrying ~w.~n", [Object]).
pick_up(Object) :-
    at(agent, Room),
    in(Object, Room),
    retractall(pos(Object, _)),
    retractall(on(Object, _)),
    assertz(carrying(agent, Object)),
    format("Picked up ~w.~n", [Object]).
pick_up(Object) :-
    format("Cannot pick up ~w: not in the same room as agent.~n", [Object]).

% put_down(+Object, +Position) — place carried object in current room
put_down(Object, Position) :-
    carrying(agent, Object),
    at(agent, Room),
    retract(carrying(agent, Object)),
    assertz(pos(Object, coordinate(Room, Position))),
    format("Put down ~w in ~w at position ~w.~n", [Object, Room, Position]).
put_down(Object, _) :-
    format("Not carrying ~w.~n", [Object]).

% ─── Navigation ─────────────────────────────────────────────

% move(+Room) — move agent one step to an adjacent room
move(NewRoom) :-
    at(agent, CurrentRoom),
    connected(CurrentRoom, NewRoom),
    retract(at(agent, CurrentRoom)),
    assertz(at(agent, NewRoom)),
    format("  -> Moved to: ~w~n", [NewRoom]).
move(NewRoom) :-
    at(agent, CurrentRoom),
    format("Cannot move: ~w is not connected to ~w.~n", [CurrentRoom, NewRoom]).

% path(+Start, +Goal, -Path) — recursive DFS path finding
path(Start, Goal, Path) :-
    path(Start, Goal, [Start], Path).
path(Goal, Goal, _, [Goal]).
path(Start, Goal, Visited, [Start|Rest]) :-
    connected(Start, Next),
    \+ member(Next, Visited),
    path(Next, Goal, [Next|Visited], Rest).

% shortest_path(+Start, +Goal, -Path) — BFS-style shortest path via findall
shortest_path(Start, Goal, ShortestPath) :-
    findall(P, path(Start, Goal, P), AllPaths),
    AllPaths \= [],
    maplist(length, AllPaths, Lengths),
    min_list(Lengths, MinLen),
    nth1(Idx, Lengths, MinLen), !,
    nth1(Idx, AllPaths, ShortestPath).

% free_slot_near(+Room, +Index, -FreeIndex) — find an empty slot near Index
free_slot_near(Room, Index, FreeIndex) :-
    FreeIndex is Index - 1,
    \+ pos(_, coordinate(Room, FreeIndex)), !.
free_slot_near(Room, Index, FreeIndex) :-
    FreeIndex is Index + 1,
    \+ pos(_, coordinate(Room, FreeIndex)).

% go_to(+Object) — navigate agent to stand next to an object
go_to(Object) :-
    in(Object, TargetRoom),
    at(agent, StartRoom),
    shortest_path(StartRoom, TargetRoom, Path),
    format("Path from ~w to ~w: ~w~n", [StartRoom, TargetRoom, Path]),
    forall((nth1(N, Path, P), N > 1), move(P)),
    pos(Object, coordinate(TargetRoom, ObjIndex)),
    (   free_slot_near(TargetRoom, ObjIndex, FreeIndex)
    ->  assertz(pos(agent, coordinate(TargetRoom, FreeIndex))),
        format("Agent positioned at slot ~w in ~w, next to ~w.~n",
               [FreeIndex, TargetRoom, Object])
    ;   format("No free slot next to ~w.~n", [Object])
    ).

% ─── Room Description ───────────────────────────────────────

% find_objects_in_room(+Room, -Objects)
find_objects_in_room(Room, Objects) :-
    findall(Obj, in(Obj, Room), Objects).

% count_objects_in_room(+Room, -Count)
count_objects_in_room(Room, Count) :-
    find_objects_in_room(Room, Objects),
    length(Objects, Count).

% describe_room(+Room) — print a summary of a room's contents
describe_room(Room) :-
    room(Room),
    find_objects_in_room(Room, Objects),
    length(Objects, Count),
    format("~n=== ~w ===~n", [Room]),
    format("Objects (~w): ~w~n", [Count, Objects]),
    findall(X-Y, (on(X, Y), in(Y, Room)), OnRelations),
    (OnRelations \= []
    ->  format("On-top relations: ~w~n", [OnRelations])
    ;   true
    ),
    findall(A-B, (next_to(A, B), in(A, Room), A @< B), Adjacent),
    (Adjacent \= []
    ->  format("Adjacent pairs: ~w~n", [Adjacent])
    ;   true
    ).

% describe_apartment — describe all rooms
describe_apartment :-
    forall(room(R), describe_room(R)).

% ─── List Operations ────────────────────────────────────────

% path_length(+Path, -Length)
path_length(Path, Length) :-
    length(Path, N),
    Length is N - 1.

% all_reachable_from(+Start, -Rooms) — list all rooms reachable from Start
all_reachable_from(Start, Rooms) :-
    findall(R, (room(R), path(Start, R, _)), Reachable),
    sort(Reachable, Rooms).

% objects_on(+Surface, -Items) — list all objects on a surface
objects_on(Surface, Items) :-
    findall(Obj, on(Obj, Surface), Items).

% ─── Arithmetic Utilities ───────────────────────────────────

% manhattan_distance(+Room, +I1, +I2, -Dist)
manhattan_distance(Room, Obj1, Obj2, Dist) :-
    pos(Obj1, coordinate(Room, N1)),
    pos(Obj2, coordinate(Room, N2)),
    Dist is abs(N1 - N2).
