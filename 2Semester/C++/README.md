# C++ — 2nd Semester Exercises

A collection of C++ programming exercises from the 2nd semester at PJWSTK. Topics progress from STL algorithms and templates through OOP, operator overloading, and graphics programming with SFML.

## Directory Overview

| Dir | Topic | C++ Standard | External Deps |
|-----|-------|:---:|:---:|
| [02](02/) | STL & Algorithms (C++20 Ranges) | C++20 | — |
| [03](03/) | Vector Algorithm Templates | C++17 | — |
| [04](04/) | STL Filtering & Graph Cycle Detection | C++17 | — |
| [05](05/) | File I/O, Lambdas & Templates | C++17 | — |
| [06](06/) | Structures, Pointers & Geometric Algorithms | C++17 | — |
| [07](07/) | Filesystem, OOP Hierarchies & RPG Characters | C++17 | — |
| [08](08/) | Static Members, Friend Management & Linked List | C++17 | — |
| [09](09/) | Operator Overloading | C++17 | — |
| [10](10/) | SFML Graphics Programming | C++17 | SFML 2.5+ |

## Exercise Summaries

### [02 — STL & Algorithms](02/)
Five tasks demonstrating C++20 STL features: conditional half-sorting with `std::accumulate`, generic N-biggest erasure, min-max range erasure with structured bindings, zero-variable boundary swap using `std::ranges::iter_swap`, and chunking a vector of enums into fixed-size arrays with idle-state evaluation.

### [03 — Vector Algorithm Templates](03/)
Template function implementations covering the same five algorithm patterns as exercise 02 but using C++17 idioms — extended with chunk swapping (`effectively_idle`) that transposes pairs of complete chunks.

### [04 — STL Filtering & Graph Theory](04/)
Four tasks: sorting with `std::sort`, a `filtered()` function that removes forbidden words from a vector, grouping words by length using `std::map`, and DFS-based cycle detection on a directed graph represented as `map<string, set<string>>`.

### [05 — File I/O, Lambdas & Templates](05/)
Six tasks covering: reading files with line numbers, lambda sum functions, a template `printVector()`, writing number pairs to a file, file normalisation (lowercase + deduplicate + sort), and a template `mapped()` function that transforms vectors via lambdas.

Includes `test_input.txt` as sample data.

### [06 — Structures, Pointers & Geometry](06/)
Four tasks demonstrating: pass-by-value / reference / pointer on a `Student` struct, semester-homogeneity check on a group of students, a `Point` struct with Euclidean distance and translation, and a `findSmallestRectangle()` algorithm using `std::numeric_limits`.

### [07 — Filesystem, Instruments & RPG Characters](07/)
Five tasks using C++17 `<filesystem>`: recursive file listing, ASCII directory-tree printing, a polymorphic `Instrument` class hierarchy (Saxophone / Violin / Piano), an RPG `Character` base class with status enum, and `Mage` / `Warrior` derived classes with custom `attack()` overrides.

### [08 — Static Members & Linked List](08/)
Two tasks: a `Person` class with a static auto-incrementing ID, bidirectional `makeFriends()`, and friends-of-friends traversal; plus a singly linked list built from scratch with duplicate prevention, `add()`, `size()`, `clear()`, and `printList()`.

### [09 — Operator Overloading](09/)
Two tasks demonstrating operator overloading: a `Resistor` class with `+`, `*`, pre-`--`, `()` (factory), and `<<` operators; and a `Student` class with pre/post `++`, `==` (identity, not state), `!` (semester > 7 check), and `<<`.

### [10 — SFML Graphics](10/)
Three interactive graphics tasks using SFML 2.5+: a rotating circle that changes colour on click, a click-to-spawn multi-circle canvas with random colours, and a bouncing sprite with click-to-nudge interaction.

## Building

Every exercise has a `CMakeLists.txt`. The standard build flow applies to all of them:

```bash
cd <exercise-dir>          # e.g. cd 03
mkdir build && cd build
cmake -DCMAKE_BUILD_TYPE=Release ..
cmake --build .
./bin/main
```

Or compile directly without CMake:

```bash
# C++17 exercises (03–09)
g++ -std=c++17 -Wall -Wextra -O2 -o main main.cpp && ./main

# C++20 exercise (02)
g++ -std=c++20 -Wall -Wextra -O2 -o main main.cpp && ./main

# SFML exercise (10)
g++ -std=c++17 main.cpp -o main -lsfml-graphics -lsfml-window -lsfml-system && ./main
```

### Installing SFML (exercise 10 only)

| Platform | Command |
|----------|---------|
| macOS | `brew install sfml` |
| Ubuntu/Debian | `sudo apt-get install libsfml-dev` |
| Windows | Download from the [SFML website](https://www.sfml-dev.org/download.php) |

## Topics Covered

- STL algorithms: `sort`, `accumulate`, `min/max_element`, `iter_swap`, `ranges::*`
- Templates and generic programming
- Lambdas and functional-style transformations
- File I/O with `<fstream>` and normalisation
- C++17 `<filesystem>` — recursive traversal and tree printing
- OOP: inheritance, polymorphism, virtual/pure-virtual functions
- Enum classes and type-safe state management
- Operator overloading (arithmetic, comparison, stream, increment, call)
- Static class members and automatic ID generation
- Manual memory management — linked list with `new`/`delete`
- Graph algorithms — DFS cycle detection
- SFML 2.5+ — window, shapes, sprites, events, animation
