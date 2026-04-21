# Java Literals and Primitive Types

Java fundamentals project focused on primitive types, literals, equality comparisons, and compilation rules related to numeric overflow.

## Scope

The project covers four small programs:

1. **Primitive types and equality comparisons**
   - declaration and initialization of:
     - `boolean`
     - `double`
     - `int`
     - `char`
   - comparison of all meaningful combinations using `==`
   - explicit indication of invalid comparisons in Java

2. **Integer literal overflow**
   - example of a program that does not compile because the integer literal is too large
   - demonstration of how the `L` suffix changes the literal type to `long`

3. **String literal example**
   - simple program using a `String` literal to display a weather message

4. **Literals with suffixes**
   - examples of numeric literals using suffixes such as:
     - `L`
     - `F`
     - `D`

## Repository Structure

```text
03/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Task1/
│       │   └── Program1.java
│       ├── Task2/
│       │   └── Main.java
│       ├── Task3/
│       │   └── Program2.java
│       └── Task4/
│           └── Program3.java
└── README.md