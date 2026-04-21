# UTP4_JM_S27765

**Author:** Jarek Michał S27765  
**Course:** Advanced Java Technologies (UTP) — PJWSTK, Semester 3

## Description

This project implements the `XList<T>` class — an extended generic list built on top of `ArrayList<T>` — providing additional ways to create and operate on lists.

## Project Structure

```
src/
├── XList.java   # Extended generic list class
└── Main.java    # Entry point demonstrating all XList features
```

## XList API

### Construction

| Method | Description |
|--------|-------------|
| `new XList<>(e1, e2, ...)` | From varargs |
| `new XList<>(collection)` | From any collection |
| `XList.of(e1, e2, ...)` | Static factory from varargs |
| `XList.of(collection)` | Static factory from collection |
| `XList.charsOf(str)` | XList of individual characters of a string |
| `XList.tokensOf(str)` | XList of whitespace-separated tokens |
| `XList.tokensOf(str, sep)` | XList of tokens split by the given separator |

### Operations

| Method | Description |
|--------|-------------|
| `union(collection)` | Returns a new XList with elements of this list followed by elements of the collection |
| `diff(collection)` | Returns a new XList with elements of this list that are not in the collection |
| `unique()` | Returns a new XList with duplicates removed, preserving order |
| `combine()` | Returns the cartesian product of the collections contained in this XList |
| `collect(Function)` | Returns a new XList by applying a function to each element |
| `join()` | Concatenates all elements into a string |
| `join(sep)` | Concatenates all elements into a string with a separator |
| `forEachWithIndex(BiConsumer)` | Iterates with access to both element and its index |

## Example Output

```
[1, 3, 9, 11]
[5, 6, 9]
[100, 200, 300]
[100, 200, 300]
[3, 4, 5]
[3, 4, 5]
[a, l, a,  , m, a,  , k, o, t, a]
[ala, ma, kota]
[A, B, C]
[1, 3, 9, 11, 5, 6, 9]
[1, 3, 9, 11, 5, 6, 9, 11]
[1, 3, 9, 11, 5, 6, 9, 11]
[1, 3, 9, 11, 5, 6, 9, 11, 100, 200, 300, 4, 4]
[1, 3, 9, 11, 5, 6, 9, 11, 100, 200, 300, 4, 4, 3, 4, 5]
[1, 9, 11, 6, 9, 11, 100, 200, 300]
[]
[1, 3, 9, 11, 5, 6, 100, 200, 300, 4]
[[a, b], [X, Y, Z], [1, 2]]
[[a, X, 1], [b, X, 1], [a, Y, 1], [b, Y, 1], [a, Z, 1], [b, Z, 1], [a, X, 2], [b, X, 2], [a, Y, 2], [b, Y, 2], [a, Z, 2], [b, Z, 2]]
aX1 bX1 aY1 bY1 aZ1 bZ1 aX2 bX2 aY2 bY2 aZ2 bZ2
a-X-1 b-X-1 a-Y-1 b-Y-1 a-Z-1 b-Z-1 a-X-2 b-X-2 a-Y-2 b-Y-2 a-Z-2 b-Z-2
[2, 4, 16, 20, 22, 60, 6, 8]
[4, 16, 22, 60, 8]
[16, 22, 60, 8]
```

## Requirements

- Java 8+
