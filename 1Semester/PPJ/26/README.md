# Java Input Streams, Custom Scanners, and Bitwise Data Compression

This project explores handling raw standard input streams (`System.in`), building custom parsing wrappers, state-managed file reading, and applying bitwise logic to compress string-based binary representations into primitive data types.

## Tasks

### Task 1 & 2 - Standard Input Stream Extraction (`System.in`)
Demonstrates direct manipulation of the native Java `InputStream` attached to the console.
* Extracts the very first byte via `.read()`.
* Utilizes `.available()` to dynamically read and map the remaining characters in the input buffer to their raw ASCII integer codes.

### Task 3 - Custom Scanner Wrapper (`MyScanner`)
A manual implementation mimicking the native `java.util.Scanner` utilizing `InputStream` processing.
* Explores manual ASCII tokenization to differentiate words, lines, and numerical digits.
* Includes dynamic mathematical reconstruction of numbers accounting for negative signs.
* Throws custom exceptions if explicitly defined positive constraints are violated.

### Task 4 - State-Managed Data Extraction (`PNWReader`)
A targeted file-reading engine filtering streams based on initialized constants (`PRIMES`, `NARCISSISTIC`, `WORDS`).
* Validates prime numbers mathematically.
* Validates Narcissistic (Armstrong) numbers recursively.
* Employs state-tracking mechanisms (`alreadyShown`) to throw an `IllegalStateException` preventing multiple read operations on an exhausted stream.

### Task 5 - Bitwise Binary Processing & Data Compression
Demonstrates the fundamental difference between text and binary memory layouts.
* Reads a 31-character text file (using 31 Bytes of memory) consisting of `'0'` and `'1'`.
* Uses the bitwise shift operator `<<` and bitwise OR `|` to sequentially pack the characters into a single 32-bit `int` variable.
* Uses the bitwise right shift `>>` and bitwise AND `&` with a hexadecimal mask (`0b1111_1111`) to manually write the integer to a binary `FileOutputStream`, effectively compressing 31 Bytes of ASCII down to 4 Bytes of binary data.

## Structure

```text
26/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── files/
│   │   ├── input.txt
│   │   ├── input5.txt
│   │   └── output.txt
│   ├── lib/
│   └── src/
│       ├── Classes/
│       │   ├── MyScanner.java
│       │   └── PNWReader.java
│       └── Main.java
└── README.md