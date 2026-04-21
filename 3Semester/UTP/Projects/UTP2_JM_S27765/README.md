# UTP2_JM_S27765

**Author:** Jarek Michał S27765  
**Course:** Advanced Java Technologies (UTP) — PJWSTK, Semester 3

## Description

This project demonstrates the use of generic interfaces and classes in Java without lambda expressions.

It implements a simple pipeline for filtering and transforming lists using:

- `Selector<T>` — a generic interface for filtering elements from a list
- `Mapper<T, R>` — a generic interface for transforming elements from type `T` to type `R`
- `ListCreator<T>` — a generic class that wraps a list and provides a fluent API:
  - `collectFrom(List<T>)` — static factory method
  - `when(Selector<T>)` — filters the list using the given selector
  - `mapEvery(Mapper<T, R>)` — transforms all elements using the given mapper

## Project Structure

```
src/
└── zad1/
    ├── Main.java         # Entry point with two test cases
    ├── ListCreator.java  # Generic list pipeline class
    ├── Mapper.java       # Generic mapping interface
    └── Selector.java     # Generic filtering interface
```

## Example Output

Running `Main` produces:

```
[11, 17, 19]
[14, 17]
```

- `test1`: filters integers less than 10 from `[1, 7, 9, 11, 12]`, then adds 10 to each → `[11, 17, 19]`
- `test2`: filters strings longer than 3 characters from `["a", "zzzz", "vvvvvvv"]`, then maps to `length + 10` → `[14, 17]`

## Requirements

- Java 8+
