# Java Randomization, Arrays and Interactive Character Processing

This project contains a single Java program that demonstrates random number generation, array processing, minimum-value search, and interactive character replacement.

The implementation is organized in one `Main.java` file and divided into four clearly separated tasks.

## Tasks

### Task 1 - Random Number in a Given Interval

The program reads two integers, `a` and `b`, defining the interval `[a, b]`, where:

- `a < b`
- both values are less than `100`

It then repeatedly draws random integers from the range `0` to `99` until a number belonging to the given interval is generated.

The program prints:
- each drawn number,
- whether it is inside or outside the interval,
- the total number of failed attempts before success.

### Task 2 - Double Array Operations

The program creates an array of 10 `double` values and fills it with random numbers.

It then:
- prints the full array,
- prints elements at even indices,
- prints elements whose integer conversion is odd.

### Task 3 - Minimum Value in a `char` Array

The program defines a `char` array and finds the index of the element with the smallest value.

It prints:
- all array elements,
- the index of the minimum element,
- the corresponding character.

### Task 4 - Interactive Character Replacement

The program creates an array of 5 random uppercase letters.

Then, in a loop, the user enters a character to search for. Each matching occurrence in the array is replaced with `'0'`.

After every step, the program:
- displays the current array,
- counts how many times the entered character appeared,
- replaces all matching occurrences with `'0'`.

The loop continues until the entire array is filled with `'0'`.

## Structure

```text
10/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md