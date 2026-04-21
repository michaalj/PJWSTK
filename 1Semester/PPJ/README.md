# Java Programming Fundamentals (PPJ) - Semester 1 Portfolio

Welcome to my Java Programming Fundamentals repository. This project serves as a portfolio of my academic coursework during the first semester. It demonstrates a clear progression from basic procedural programming and algorithmic thinking to advanced Object-Oriented Programming (OOP), low-level memory operations, and complex data structures.

All tasks have been strictly implemented using core Java (JDK 8+), intentionally avoiding high-level collections (like `ArrayList`) to demonstrate a deep, foundational understanding of how arrays, memory, and algorithms work under the hood.

## 🧠 Core Competencies Demonstrated

* **Algorithmic Problem Solving:** Sorting algorithms (Bubble Sort), K-Way Merge, Prime and Narcissistic number generation, multi-dimensional array matrix manipulations, and recursive string processing.
* **Object-Oriented Programming (OOP):** Encapsulation, Multi-level Inheritance, Polymorphism, Method Overriding, Constructor Chaining, and the Factory Pattern.
* **Low-Level Data Manipulation:** Extensive use of Bitwise operators (`<<`, `>>`, `&`, `|`) for custom numeral system conversions (Base-2, 4, 8, 16) and raw binary file compression.
* **Data Structures:** Implementation of custom dynamic arrays, circular buffers, and manual linked-list-based Queues (FIFO).
* **I/O & Error Handling:** Deep dive into `InputStream`, `FileOutputStream`, custom Exception classes, and building manual wrappers mimicking native `Scanner` behavior.
* **Regex:** Advanced pattern matching, text validation, and server log parsing using the `java.util.regex` API.

## 📂 Repository Structure & Progression

The repository is divided into numbered directories, each representing a specific academic milestone, culminating in a final comprehensive project.

### Phase 1: Procedural Logic & Arrays
* **Algorithms & Math:** Implementing core math concepts, Armstrong numbers, matrix generation, and palindrome validation (iterative and recursive).
* **Array Manipulations:** Creating dynamic array resizing logic, boolean segregation, consecutive value swapping, and multidimensional jagged arrays.
* **Games:** A fully functional Tic-Tac-Toe engine operating under extreme constraints (using only bitmasks and a single 1D byte array).

### Phase 2: Object-Oriented Design (Folders `19`, `21`, `23`, `24`)
* **Classes & State:** Modeling real-world objects (`Fruit`, `Person`, `Balloon`, `Donkey`) with strict encapsulation and dynamic array tracking.
* **Static Members:** Implementing class-level variables, counter states, and Factory patterns (`Ball`).
* **Inheritance & Polymorphism:** Creating shape hierarchies (`Rectangle`, `Cuboid`, `Triangle`), overriding default behaviors, and processing polymorphic arrays using the `instanceof` operator.
* **Multi-level Hierarchies:** Designing a phone evolution architecture (`Phone` -> `MobilePhone` -> `Smartphone`) with overridden methods simulating call histories and contact resolution.

### Phase 3: Streams, IO, and Regex (Folders `25`, `26`, `27`)
* **Byte Streams:** Reading and manipulating raw `FileInputStream` data without high-level wrappers.
* **Bitwise Operations:** Compressing a 31-byte text file into a 4-byte binary integer, and manually extracting exact bit groups to convert decimals to hexadecimals.
* **Custom Scanners:** Building a custom `MyScanner` class to manually parse words, lines, and integers from native input streams.
* **Regular Expressions:** Parsing simulated IPv4 server logs, validating complex date formats, and identifying specific alphanumeric patterns.

### Phase 4: The Final Project (`Project`)
A culminating, multi-package simulation merging all learned paradigms:
* **Monster Arena:** A combat simulator generating monsters, executing a Round Robin tournament, and algorithmically sorting the winners based on internal state management.
* **University Management:** An infrastructure simulator utilizing object composition to assign randomly generated students (with auto-incrementing static IDs) into dynamic arrays of Rooms across a University instance.

## ⚙️ Technologies Used
* **Language:** Java (SE 8+)
* **Libraries:** `java.io.*`, `java.util.regex.*`, `java.util.Scanner`
* **Concepts:** Strict OOP, Bitwise Logic, File I/O, Regex, Recursion

## 🚀 How to Run

Each numbered folder contains a `Main/` subdirectory which is a self-contained VS Code Java project. Open any `Main/` folder in VS Code with the Java Extension Pack installed — the source paths, output directory, and library references are pre-configured in `.vscode/settings.json`.

To compile and run manually from the terminal, for example the Final Project:

```bash
cd Project/Main
mkdir -p bin
javac -d bin src/monsters/*.java src/university/*.java src/Main.java
java -cp bin Main