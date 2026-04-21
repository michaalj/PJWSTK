# Lab 04 – Lambda Expressions

## Tasks

### Task 1 – Lambda Expressions for Non-Functional Interfaces
**Source:** `src/task1/`

A Swing GUI application demonstrating lambda expressions with a custom functional interface `MousePressListener` that extends `MouseListener`. Clicking, hovering over, or leaving the button prints `OK` to the console.

**Run:** Execute `task1.Main`

### Task 2 – Function Composition with Lambda Expressions
**Source:** `src/task2/`

The `InputConverter<T>` class accepts any input and chains multiple `Function` objects via the `convertBy(Function...)` method to progressively transform data.

**Setup:** Place `LamComFile.txt` in your home directory (`~/LamComFile.txt`) with content such as:
```
Cars:
- Fiat: 15, Ford: 20
- Opel: 8, Mitsubishi: 10
```

**Run:** Execute `task2.Main` (optionally pass numeric strings as arguments)

## Project Structure
```
src/
  task1/  – MousePressListener.java, Main.java
  task2/  – InputConverter.java, Main.java
```
