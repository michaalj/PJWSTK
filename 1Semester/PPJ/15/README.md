# Java Methods, Scope, and Matrix Operations

This project contains a single Java program that introduces method declaration, parameter passing mechanics (pass-by-value vs. reference), multi-dimensional matrix mathematics, and method-driven command-line interfaces.

The implementation is organized in one `Main.java` file and divided into four cleanly mapped tasks.

## Tasks

### Task 1 - Basic Void Method

A warm-up task that demonstrates the creation of a simple `void` method named `show()`. The method accepts a single integer parameter and prints it to the standard output, proving method invocation from the `main` block.

### Task 2 - Variable Scope and Pass-By-Value

The program declares a local variable `wrt = 5` and passes it to a `modifyValue()` method, which multiplies the incoming parameter by 5. The program prints the variable's state before, inside, and after the method call.

This task explicitly demonstrates:
* **Pass-by-value mechanics:** In Java, primitive data types are passed by value. The method receives a copy of the variable, meaning modifications inside the method do not affect the original variable in the `main` scope.

### Task 3 - 8x8 Matrix and Diagonal Aggregation

The program generates an 8x8 two-dimensional `float` array and calculates the sums of both the main (left-to-right) and anti (right-to-left) diagonals.

Strict separation of concerns was applied by isolating specific operations into standalone methods:
* `getRandomFloat()` - handles single value generation.
* `fillMatrix()` - handles iterating through the matrix and populating it.
* `printMatrix()` - handles formatted console output.

### Task 4 - Method-Driven Dice Simulator

An interactive command-line application that simulates rolling two 6-sided dice. Results are stored in a dynamic array of arrays (`int[][]`), where each sub-array represents a single instance of rolling two dice.

Instead of writing logic inside the `while` loop, the commands are fully abstracted into methods:
* `performRoll()` - Generates the random numbers, creates a new structurally larger history array, copies old values, appends the new roll, and returns the expanded array.
* `showRolls()` - Iterates through the stored array and prints the sequential history of all rolls.

## Structure

```text
15/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md