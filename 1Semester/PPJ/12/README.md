# Java Arrays, Intersections and Permutation Visualization

This project contains a single Java program that demonstrates array merging, intersection detection, missing-value extraction, palindrome verification, boolean array splitting, and permutation map visualization.

The implementation is organized in one `Main.java` file and divided into four clearly separated tasks.

## Tasks

### Task 1 - Merge, Intersection and Missing Elements

The program creates two arrays, arr1 and arr2, filled with random integer values.

It then performs three operations:

creates a new array containing all elements from both arrays,
creates a new array containing the values present in both arrays,
creates a new array containing all integer values between the minimum and maximum values from both arrays that do not appear in either array.

### Task 2 - Palindrome Array Check

The program checks whether the following array:

int[] tab = {1, 2, 3, 4, 4, 3, 2, 1};

reads the same from left to right and from right to left.

It prints:

the array content,
a boolean result indicating whether the array is a palindrome.

### Task 3 - Splitting a Boolean Array

The program creates a one-dimensional boolean array filled with random true and false values.

It then creates two new arrays:

one containing all true values,
one containing all false values.

### Task 4 - Permutation Map Visualization

The program creates an integer array of random size from 10 to 15 and fills it with consecutive values starting from 0.

Next, it:

shuffles all elements,
prints the shuffled sequence,
visualizes the permutation as a grid using * and . characters.

Each column corresponds to a position in the permutation, and each row corresponds to a value.
An asterisk marks the mapped position of a value.

## Structure

```text
12/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md