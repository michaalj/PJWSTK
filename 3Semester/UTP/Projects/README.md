# UTP — Advanced Java Technologies

**Author:** Jarek Michał S27765  
**Course:** Advanced Java Technologies (UTP) — PJWSTK, Semester 3

A series of Java projects covering core language features: generics, lambda expressions, streams, collections, reflection, annotations, and scripting integration.

---

## Projects

### [UTP1](UTP1_JM_S27765/) — Swing GUI: Countries Table
A Swing desktop application that displays a sortable table of world countries loaded from a text file. Each row shows the country name, its ISO code, and a flag image rendered directly in the table cell.

**Key concepts:** Swing (`JTable`, `JFrame`, `TableCellRenderer`), file I/O, anonymous classes

---

### [UTP2](UTP2_JM_S27765/) — Generic Pipeline (without lambdas)
Implementation of a generic list pipeline using custom `Selector<T>` and `Mapper<T, R>` interfaces and a `ListCreator<T>` class. Anonymous inner classes are used instead of lambdas.

**Key concepts:** Generics, anonymous inner classes, custom functional interfaces

---

### [UTP3](UTP3_JM_S27765/) — Generic Pipeline (with lambdas & Streams)
The same filtering and mapping pipeline from UTP2, reimplemented in two ways: using `ListCreator` with lambda expressions (`Predicate`, `Function`), and then using the Java Streams API.

**Key concepts:** Lambda expressions, `Predicate`, `Function`, `Stream`, `Collectors`

---

### [UTP4](UTP4_JM_S27765/) — XList
A custom generic list class `XList<T>` extending `ArrayList<T>`, providing a fluent API for list creation, filtering, mapping, deduplication, cartesian products, joining, and indexed iteration.

**Key concepts:** Generics, inheritance, `ArrayList`, `BiConsumer`, `Function`, cartesian product algorithm

---

### [UTP5](UTP5_JM_S27765/) — ProgLang: Programmer–Language Map
Reads a TSV file of programming languages and their practitioners, then exposes multiple map views: raw maps, sorted by popularity, sorted by number of known languages, and filtered. Generic `sorted()` and `filtered()` utility methods accept any `Map<K, V>` with a comparator or predicate.

**Key concepts:** `LinkedHashMap`, `LinkedHashSet`, `Comparator`, `Predicate`, streams, generics

---

### [UTP6](UTP6_JM_S27765/) — Macroeconomic Modeling with Groovy Scripting
A reflection-based modeling framework. `Controller` loads TSV economic data, binds it to model fields via a custom `@Bind` annotation, invokes the model's `run()` method, and executes Groovy scripts for post-processing. Results are returned as a TSV table.

**Key concepts:** Reflection, custom annotations (`@Retention`), `ScriptEngine` (Groovy), `LinkedHashMap`, fluent API

---

## Requirements

- Java 8+
- UTP6 additionally requires `groovy-all-2.4.5.jar` (included in `UTP6_JM_S27765/lib/`)
