# Java Array Sorting Algorithms: Bubble Sort

This project contains a single Java program that demonstrates fundamental sorting algorithms, specifically focusing on the Bubble Sort algorithm implemented both iteratively and recursively.

The implementation is organized in one `Main.java` file and divided into three cleanly mapped tasks.

## Tasks

### Task 1 - Array Element Swapper (`swap`)

A fundamental utility method that takes an integer array and two indices (`source` and `destination`), securely swapping their values using a temporary variable. This method serves as the foundational building block for the subsequent sorting algorithms, adhering to the DRY (Don't Repeat Yourself) principle.

### Task 2 - Iterative Bubble Sort (`bubleSortIt`)

An implementation of the classic Bubble Sort algorithm using nested `for` loops. 
The algorithm repeatedly steps through the list, compares adjacent elements, and swaps them if they are in the wrong order (ascending). The inner loop is optimized to ignore the last `i` elements during each pass, as they have already successfully "bubbled" to their correct final positions.

### Task 3 - Recursive Bubble Sort (`bubleSortRe`)

An advanced refactoring of the Bubble Sort algorithm using recursion instead of an outer loop. 
The method performs a single complete pass of adjacent swaps (pushing the maximum value to the end of the array constraint) and then recursively calls itself with a reduced array length parameter (`n - 1`).

This task demonstrates:
* **Method Overloading:** Providing a clean public interface `bubleSortRe(int[] tab)` that internally triggers the recursive engine `bubleSortRe(int[] tab, int n)`.
* **Recursive State Management:** Using the length parameter `n` to shrink the operational window until the base case (`n == 1`) is reached, seamlessly stopping the recursion.

## Structure

```text
18/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md