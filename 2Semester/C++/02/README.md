# C++ STL & Algorithms Practice

This repository contains a collection of C++ exercises focusing on the Standard Template Library (STL), iterator manipulation, and modern C++20 features. It demonstrates safe memory handling, generic programming using templates, and concise algorithmic problem-solving.

## 🚀 Features & Task Breakdown

### Task 1: Conditional Half Sorting (`sort_bigger_half`)
Splits a vector of integers into two halves and calculates their respective sums using `std::accumulate`. It then dynamically applies `std::sort` only to the half with the greater sum.

### Task 2: Generic N-Biggest Erasure (`erase_n_biggest`)
A templated function (`template <typename T>`) designed to work with any comparable data type. It safely locates and removes the $n$ largest elements from a vector using `std::max_element` and `std::vector::erase`, handling edge cases like out-of-bounds requests safely.

### Task 3: Min-Max Range Erasure (`erase_between_minmax`)
Utilizes structured binding with `std::minmax_element` to simultaneously locate the smallest and largest elements in a vector. It calculates the positional distance between them and erases all elements strictly residing between those two boundaries.

### Task 4: Zero-Variable Boundary Swap (`exchange_boundaries`)
Demonstrates the power and conciseness of **C++20 Ranges**. It swaps the minimum and maximum elements in a vector in a single line of code using `std::ranges::iter_swap` combined with `std::ranges::min_element` and `std::ranges::max_element`, strictly adhering to a "zero additional variables" constraint.

### Task 5: Chunking & State Evaluation (`chunk` & `effectively_idle`)
* **Chunking:** Safely partitions a dynamic `std::vector` of strongly-typed enums (`enum class move`) into fixed-size contiguous blocks (`std::array<move, 3>`), automatically padding incomplete chunks with default `idle` values.
* **State Evaluation:** Iterates through the generated chunks to calculate the net directional balance (left vs. right) to determine if a sequence of moves is effectively stationary.

## 🛠 Prerequisites

Because Task 4 utilizes `std::ranges`, a **C++20 compliant compiler** is required to build this project.
* **Clang:** 10.0 or newer
* **GCC:** 10.0 or newer
* **MSVC:** 19.29 or newer

## 💻 Compilation & Execution

Open your terminal, navigate to the directory containing `main.cpp`, and run the following commands:

**1. Compile the code (using Clang):**
```bash
clang++ -std=c++20 main.cpp -o main