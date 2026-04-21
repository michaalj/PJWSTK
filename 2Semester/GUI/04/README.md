# GUI — Lab 04: Java Collections & Maps

Explores the Java Collections Framework, focusing on key-value associations using `Map` and correct object identity for hash-based collections.

## Demonstrated Concepts

- **`LinkedHashMap` & One-to-Many:** Associates a `Person` key with a `List<Car>` value, modelling a person owning multiple vehicles.
- **`equals()` & `hashCode()`:** `Person` overrides both methods so the map compares objects by name values rather than memory addresses.
- **Enumerations:** `Car.Brand` enum enforces type-safe manufacturer selection.
- **`entrySet()` Iteration:** Simultaneously accesses keys and values; `values()` filters cars by registration prefix.

## Set Up and Run

```bash
cd 04/Main
javac -d bin src/*.java
java -cp bin Main
```

## Structure

```
04/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Car.java
│       ├── Main.java
│       └── Person.java
└── README.md
```
