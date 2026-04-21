# Java Matrix Verification and Number Theory Algorithms

This project contains a single Java program that demonstrates advanced 2D array verification, number manipulation via digit extraction, Armstrong number validation, and geometric coordinate calculation.

The implementation is organized in one `Main.java` file and divided into four cleanly separated methods representing specific tasks.

## Tasks

### Task 1 - 2D Array Equality (`isEqual`)

A method that rigorously checks if two 2D arrays are strictly identical. 
The algorithm handles jagged (non-rectangular) arrays by first validating the length of the primary array, then iterating through to validate the length of every nested array before ultimately comparing the individual integer elements.

### Task 2 - Digit Extraction (`splitToDigits`)

A method that takes a positive integer and splits it into an array of its constituent digits.
It utilizes a custom helper method `countDigits()` to determine the exact required size for the target array, avoiding the use of strings or dynamic collections. It then populates the array using mathematical modulo (`% 10`) operations.

### Task 3 - Armstrong Number Validation (`isArmstrongNumber`)

A method that evaluates if a given integer is a Narcissistic (Armstrong) number.
It practices excellent code reusability (DRY principle) by calling the `splitToDigits` method from Task 2 to retrieve the array of digits. It then calculates the sum of each digit raised to the power of the total number of digits and compares it against the original input.

### Task 4 - Screen Square Calculator (`calculateSquares`)

A mathematical algorithm designed to calculate how many fully visible squares of a given side length can fit within a defined screen width and height.
It generates a 2D integer array containing the exact $(X, Y)$ coordinates for the top-left corner of every square that fits on the grid.

## Structure

```text
16/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md