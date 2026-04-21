# UTP3_JM_S27765

**Author:** Jarek Michał S27765  
**Course:** Advanced Java Technologies (UTP) — PJWSTK, Semester 3

## Description

This project demonstrates two approaches to filtering and transforming lists in Java, using lambda expressions and streams.

Both tasks process a list of flight routes in the format `DEPARTURE ARRIVAL PRICE_EUR` and return only those departing from Warsaw (`WAW`), with prices converted to PLN.

## Project Structure

```
src/
├── zad1/
│   ├── ListCreator.java  # Generic list pipeline class using Predicate and Function
│   └── Main.java         # Uses ListCreator with lambda expressions
└── zad2/
    └── Main.java         # Same logic implemented with Java Streams API
```

## Tasks

### zad1 — Custom ListCreator with lambdas

`ListCreator<T>` provides a fluent API:
- `collectFrom(List<T>)` — static factory method
- `when(Predicate<T>)` — filters elements matching the predicate
- `mapEvery(Function<T, R>)` — transforms each element

### zad2 — Java Streams

The same filtering and mapping logic reimplemented using `Stream.filter()`, `Stream.map()`, and `Collectors.toList()`.

## Example Output

Both tasks produce identical output:

```
to HAV - price in PLN: 5160
to DPS - price in PLN: 8600
to HKT - price in PLN: 4300
```

## Requirements

- Java 8+
