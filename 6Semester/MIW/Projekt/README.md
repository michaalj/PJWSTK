# Project — Home Navigation System (Prolog)

## Topic
A Prolog knowledge base modelling a 5-room apartment. An agent can navigate between rooms, interact with objects, and query spatial relationships.

## Apartment Layout
```
[living_room] <-> [hallway] <-> [kitchen]
                     |
                  [bedroom]
                     |
                  [bathroom]
```

## Features

### Facts (Terms)
- 5 rooms: `living_room`, `hallway`, `kitchen`, `bedroom`, `bathroom`
- Furniture and objects with positions: `pos(Object, coordinate(Room, Index))`
- Stacked objects: `on(Object, Surface)` — e.g. `on(remote, coffee_table)`
- Agent location: `at(agent, Room)`

### Spatial Concepts (Clauses)
| Predicate | Description |
|-----------|-------------|
| `in(X, Room)` | Object is in a room (direct or via `on/2`) |
| `next_to(X, Y)` | Adjacent indices in the same room |
| `near(X, Y)` | Within 2 positions in the same room |
| `between_objects(X, Y, Z)` | X is between Y and Z |
| `above(X, Y)` | X is directly on top of Y |
| `connected(X, Y)` | Rooms share a door |

### Dynamic Elements
| Predicate | Description |
|-----------|-------------|
| `add_object(Name, Room, Pos)` | Add furniture with duplicate check |
| `remove_object(Name)` | Remove object and all relations |
| `pick_up(Object)` | Agent picks up an object (moves to `carrying/2`) |
| `put_down(Object, Pos)` | Agent places object in current room |

### Navigation (Recursion + Lists)
| Predicate | Description |
|-----------|-------------|
| `path(Start, Goal, Path)` | DFS path finding with visited tracking |
| `shortest_path(Start, Goal, Path)` | Find the shortest path via `findall` |
| `go_to(Object)` | Navigate agent to stand next to an object |
| `move(Room)` | Move agent one step (checks connectivity) |
| `all_reachable_from(Start, Rooms)` | All rooms reachable from a starting room |

### Utility Predicates
| Predicate | Description |
|-----------|-------------|
| `describe_room(Room)` | Print room contents and relations |
| `describe_apartment` | Describe all rooms |
| `find_objects_in_room(Room, Objects)` | List all objects in a room |
| `count_objects_in_room(Room, Count)` | Count objects in a room |
| `objects_on(Surface, Items)` | List objects on a surface |
| `manhattan_distance(Room, A, B, Dist)` | Position distance between two objects |

## Files
```
Projekt/
├── assignment.txt
└── solution/
    └── home_navigation.pl    # Full Prolog knowledge base
```

## How to Run
```prolog
% Load in SWI-Prolog:
?- [solution/home_navigation].

% Example queries:
?- go_to(tv).
?- describe_room(living_room).
?- shortest_path(bathroom, living_room, Path).
?- pick_up(remote).
?- put_down(remote, 6).
?- find_objects_in_room(kitchen, Objects).
?- near(sofa, coffee_table).
?- add_object(lamp, bedroom, 4).
?- remove_object(lamp).
```

## Prolog Language Elements Used
- Terms, compound terms (facts)
- Clauses and rule definitions
- Dynamic predicates (`assertz`, `retract`, `retractall`)
- Recursion (path finding)
- Unification and cut (`!`)
- Lists (`findall`, `member`, `nth1`, `length`, `sort`)
- Arithmetic (`abs`, `is`, `=<`, comparison operators)
