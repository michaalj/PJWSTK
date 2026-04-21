# UTP5_JM_S27765

**Author:** Jarek Michał S27765  
**Course:** Advanced Java Technologies (UTP) — PJWSTK, Semester 3

## Description

This project implements the `ProgLang` class for processing a programmer–language dataset from a TSV file. It provides various map views of the data with sorting and filtering capabilities via generic utility methods.

## Project Structure

```
src/
├── ProgLang.java   # Core data processing class
└── Main.java       # Entry point demonstrating all ProgLang features
```

## Input Format

The program reads `Programmers.tsv` from the user's home directory. Each line contains a programming language followed by programmer names, separated by tabs:

```
Language<TAB>Name1<TAB>Name2<TAB>...
```

Example (`~/Programmers.tsv`):

```
Groovy	Z	Y	X	D
Java	V	B	C	D	A	Z
C++	G	J	H
C#	P	S	Q	V	D
Scala	A	D	A
```

## ProgLang API

| Method | Description |
|--------|-------------|
| `ProgLang(filePath)` | Constructor — reads and parses the TSV file |
| `getLangsMap()` | `language → Set<programmers>`, in file order |
| `getProgsMap()` | `programmer → Set<languages>`, in file order |
| `getLangsMapSortedByNumOfProgs()` | Languages sorted descending by number of programmers; alphabetically on tie |
| `getProgsMapSortedByNumOfLangs()` | Programmers sorted descending by number of languages; alphabetically on tie |
| `getProgsMapForNumOfLangsGreaterThan(n)` | Programmers knowing more than `n` languages |
| `sorted(map, comparator)` | Generic — returns a sorted copy of any map |
| `filtered(map, predicate)` | Generic — returns a filtered copy of any map |

The `sorted` and `filtered` methods are fully generic (`<K, V>`) and can be applied to any `Map<K, V>` with an appropriate comparator or predicate.

## Requirements

- Java 8+
- `~/Programmers.tsv` present at runtime
