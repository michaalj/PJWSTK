# C++ File I/O, Lambdas, and Templates

## Overview

C++ project demonstrating file operations, lambda functions, template functions, and STL algorithms.

## Requirements

- **C++17** compiler
- **Standard Library**: fstream, vector, algorithm, sstream

## Compilation

```bash
g++ -std=c++17 -Wall -Wextra -O2 -o main main.cpp
./main
```

## Tasks

### Task 1: File Reader with Line Numbers
- Reads text file
- Displays each line with line number
- File path from standard input

### Task 2: Lambda Function
- Lambda that calculates sum of two parameters
- Displays result in row
- Saves result to variable

### Task 3: Template printVector
- Template function accepting vector of any type
- Prints all elements

### Task 4: User Input to File Pairs
- Reads numbers from user (space-separated)
- Writes consecutive pairs to file
- Last number paired with -1 if odd count

**Example:**
```
Input: 1 3 9 12 4 30
Output file:
1 3
9 12
4 30
```

### Task 5: File Normalization
- Reads lines from text file
- Normalizes: lowercase, removes duplicates, sorts
- Saves to new file
- Compares two normalization methods

### Task 6: Mapped Function
- Template function with auto return type
- Takes vector and function
- Returns vector of function results
- Uses std::vector<std::string> and lambdas

**Example:**
```cpp
auto chara = mapped(strings, [](string s) { return s.front(); });
auto sizea = mapped(strings, [](string s) { return s.size(); });
```

## Expected Output

### Task 6 Output:
```
a d j l
3 6 2 4
```

## Files Created

- `output.txt` - Problem 4 output
- `normalized_[filename]` - Problem 5 output

## Usage

Run program - all problems execute in sequence.
For interactive problems (1, 4, 5), provide input when prompted.