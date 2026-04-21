# Java I/O Streams, Algorithmic Merging, and Bitwise Operations

This project focuses on low-level file processing, algorithmic data sorting using the K-Way Merge algorithm, and mathematical conversions using bitwise operators.

## Tasks

### Task 1 - Low-Level File Reading (`FileInputStream`)
Demonstrates how to read a text file raw byte by byte using `FileInputStream`, bypassing higher-level wrappers like `Scanner` or `BufferedReader`, and dynamically casting the ASCII integer values back to `char`.

### Task 2 - Raw Data Parsing
Extracts integer values from a space-delimited text file strictly using byte streams. 
* Avoids `String.split()`.
* Iterates through bytes, logically separating numbers from whitespaces, and mathematically rebuilding the integers (`currentValue = currentValue * 10 + (val - '0')`) to calculate their sum.

### Task 3 - Dynamic File Generation and Sorting
Takes user input to generate a specified number of files (`inputDataX.txt`) inside the `files` directory.
* Generates 10 random integers per file (0-10,000).
* Implements a Bubble Sort algorithm to write the data into the files in strictly ascending order using a `PrintWriter`.

### Task 4 - K-Way Merge Algorithm (Strict Constraints)
A highly advanced algorithmic solution merging `N` sorted files into a single `result.txt` file without loading all data into memory.
* **Memory Constraint:** Only stores *one* number from each file in RAM at any given time.
* Uses an array of `Scanner` objects to hold the streams open simultaneously.
* Evaluates the array of currently loaded numbers, pushes the minimum value to the output file, and advances the stream *only* for the file that provided that minimum value, utilizing a sentinel value (`100000`) for exhausted streams.

### Task 5 - Bitwise Numeral System Conversions
Converts a base-10 integer into Binary, Quaternary (Base 4), Octal, and Hexadecimal strictly using **Bitwise Operators** (`>>`, `&`).
* Extrapolates exact bit groups per base: `& 1` (Binary), `& 0b11` (Quaternary), `& 0b111` (Octal), and `& 0b1111` (Hexadecimal).
* Automatically handles ASCII offsets for Hexadecimal letters (`A-F`).

## Structure

```text
25/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── files/
│   │   ├── file.txt
│   │   ├── inputData1.txt
│   │   ├── inputData2.txt
│   │   ├── inputData3.txt
│   │   └── inputData4.txt
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md