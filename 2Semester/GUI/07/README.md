# GUI — Lab 07: Event Handling and State Management

Makes graphical interfaces interactive using `ActionListener`, dynamic input handling, and multi-base number arithmetic.

## Demonstrated Concepts

### Task 1 — Basic Event Handling (`AdderApp`)
- Lambda `ActionListener` reads two `JTextField` values, parses them with `Integer.parseInt()`, and displays the sum on the button.
- `NumberFormatException` is caught and reported via `JOptionPane`.

### Task 2 — Programmer Calculator (`ProgrammerCalculator`)
- Nested layout managers (`BorderLayout`, `FlowLayout`, `GridLayout`) build a hex keypad with a display and `TitledBorder`.
- `Long.parseLong(string, radix)` and `Long.toString(number, radix)` convert between Binary (2), Decimal (10), and Hexadecimal (16).
- `updateButtonStates()` dynamically disables invalid digit buttons (e.g. `A–F` in Binary mode).
- Boolean flags and an operator string manage the accumulator state machine.

## Set Up and Run

```bash
cd 07/Main
javac -d bin src/task1/*.java src/task2/*.java

java -cp bin task1.AdderApp
java -cp bin task2.ProgrammerCalculator
```

## Structure

```
07/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── task1/
│       │   └── AdderApp.java
│       └── task2/
│           └── ProgrammerCalculator.java
└── README.md
```
