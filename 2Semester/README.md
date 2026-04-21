# Semester 2 — PJWSTK

Academic coursework from the second semester at PJATK (Polish-Japanese Academy of Information Technology).

## Courses

| Course | Description | Technologies |
|--------|-------------|-------------|
| [C++](C++/) | C++ programming — STL, templates, OOP, operator overloading, graphics | C++, SFML |
| [GUI](GUI/) | Graphical User Interface — Swing, JavaFX animations, FXML-based UI design | Java, Swing, JavaFX, Maven |
| [RBD](RBD/) | Relational Databases — schema design, constraints, sequences, views, window functions | Oracle SQL |

---

## C++ Overview

A progression through modern C++ covering STL algorithms and containers, function and class templates, OOP with operator overloading, and 2D graphics programming with the SFML library.

See [C++/README.md](C++/README.md) for the full breakdown.

## GUI Overview

A progression from core Java OOP through Swing to JavaFX:

- **Labs 01–05:** OOP refresher, abstract classes, interfaces, Java Collections, multithreading
- **Labs 06–09:** Swing — custom painting, layout managers, event handling, custom `ListModel` / `TableModel`
- **Labs 11–13:** JavaFX — animations, transitions, FXML-based UI design with controllers (Maven projects)

See [GUI/README.md](GUI/README.md) for the full breakdown.

## RBD Overview

A single end-to-end database project — **AirCore** — modelling the core operations of a commercial airline:

- 26 tables, 10 views, 20 queries, 15 integrity tests
- ISA inheritance pattern, Oracle sequences + BEFORE INSERT triggers
- Window functions: `RANK`, `ROW_NUMBER`, `LAG`/`LEAD`, `NTILE`, `FIRST_VALUE`, `PERCENT_RANK`

See [RBD/AirCore/README.md](RBD/AirCore/README.md) for the full breakdown.
