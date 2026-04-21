# GUI — Lab 01: OOP Refresher

A refresher of Object-Oriented Programming principles before diving into Graphical User Interfaces. The goal was to design the class structure to support a pre-defined `Main` execution block without modifying it.

## Demonstrated Concepts

- **Inheritance & Upcasting:** `Student` extends `Person`. The main method safely casts a student to its parent type, demonstrating polymorphism.
- **Custom Exceptions:** `TooManyStudentsException` extends `Exception` and is thrown when the internal fixed-size student array overflows.
- **Encapsulation & Composition:** `Subject` encapsulates course state, holding an array of `Student` objects and a `Person` as the teacher.
- **Custom `toString()`:** Dynamically builds output strings using `StringBuilder`.

## Set Up and Run

```bash
cd 01/Main
javac -d bin src/*.java
java -cp bin Main
```

## Structure

```
01/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       ├── Person.java
│       ├── Student.java
│       ├── Subject.java
│       └── TooManyStudentsException.java
└── README.md
```
