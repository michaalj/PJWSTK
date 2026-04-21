# Java Arrays: Majority Elements, Jagged Matrices, and Dynamic Stacks

This project contains a single Java program that demonstrates advanced array traversals, 2D jagged array instantiation, and the construction of a fully interactive, dynamically resizing data structure (Stack) strictly using primitive arrays.

The implementation is organized in one `Main.java` file and divided into four cleanly mapped tasks.

## Tasks

### Task 1 - Sorted Array Majority Element

The program analyzes a pre-sorted integer array to determine if any element appears at least `n/2` times. Because the array is sorted, the algorithm uses a highly optimized O(N)interval-checking logic (`arr[i] == arr[i + requiredCount - 1]`) rather than mapping out raw frequencies.

### Task 2 - 2D Jagged Arrays

The program dynamically generates three separate one-dimensional arrays, each with a random length (between 2 and 6 elements), and fills them with random integers. These arrays are then unified into a single two-dimensional array (matrix) and printed to the console.

### Task 3 & 4 - Interactive Dynamic Stack (CLI)

The program provides a command-line interface allowing the user to push (`add <number>`) and pop (`get`) elements to/from an array mimicking Stack behavior.

The logic implements strict constraints and advanced features:
* **Value Constraints:** Only accepts values from `-5` to `5`. Any value outside this range triggers an immediate display of the array's current state followed by a full program termination (`System.exit(0)`).
* **State Visualization:** The array contents (excluding unused memory slots) are printed *before* and *after* every operation.
* **Auto-Resizing (Task 4):** The underlying array begins with a fixed capacity of 3. Once full, the program intercepts the next `add` command, warns the user, and automatically allocates a new array double the previous size, copying all elements over before inserting the new data.

## Structure

```text
14/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md