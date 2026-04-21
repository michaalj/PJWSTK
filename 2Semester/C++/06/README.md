# C++ Student and Point Data Structures

## Overview

A C++ project demonstrating fundamental concepts of structures, pointers, references, and algorithms. The project implements four progressive problems focusing on data structure manipulation, vector operations, and geometric calculations.

## Features

- Modern C++ standards support (C++17)
- Cross-platform compatibility (Windows, Linux, macOS)
- CMake-based build system
- Demonstrates pass-by-value, pass-by-reference, and pass-by-pointer
- Vector operations and algorithmic problem solving
- Geometric calculations with Point structure
- Rectangle bounding box computation

## Requirements

### Minimum Requirements

- **Compiler**: 
  - GCC 7.0+ / G++ 7.0+ (for C++17 support)
  - Clang 5.0+
  - MSVC 19.14+ (Visual Studio 2017+)
- **CMake**: 3.16 or higher (optional, can compile directly with g++)
- **Operating System**: Windows 10+, Ubuntu 18.04+, macOS 10.13+

### Dependencies

- **Standard Library**: C++17 STL (no external dependencies required)
  - `<iostream>` - input/output operations
  - `<string>` - string handling
  - `<vector>` - dynamic arrays
  - `<cmath>` - mathematical functions (sqrt)
  - `<limits>` - numeric limits for min/max values

## Project Structure

```
project-root/
├── CMakeLists.txt              # CMake build configuration
├── README.md                   # This file
├── main.cpp                    # Main source file with all 4 problems
└── build/                      # Build output directory (created during compilation)
```

## Task Descriptions

### Task 1: Student Structure with Different Parameter Passing

Creates a `Student` structure with three fields:
- `name` (string)
- `surname` (string)
- `studentNumber` (int)

Implements three methods demonstrating different parameter passing mechanisms:
1. **Pass by value** (`modifyByCopy`) - receives a copy, original unchanged
2. **Pass by reference** (`modifyByReference`) - receives reference, can modify original
3. **Pass by pointer** (`modifyByPointer`) - receives pointer, can modify original

**Key Learning**: Demonstrates the difference between value semantics and reference semantics.

### Task 2: Student Group Semester Check

Extends the Student structure with a `semester` field. Implements:
- `StudentWithSemester` structure
- `allStudentsOnSameSemester()` function that checks if all students in a vector are on the same semester

**Key Learning**: Vector iteration, boolean logic, and function design with const references.

### Task 3: Point Structure

Creates a `Point` structure representing coordinates on a 2D plane:
- Fields: `x` and `y` (doubles)
- Constructor for initialization
- `print()` - displays coordinates in format `[ x, y ]`
- `distanceFrom()` - calculates Euclidean distance to another point
- `move()` - changes coordinates by given deltas

**Key Learning**: Structure methods, constructor usage, mathematical calculations.

### Task 4: Smallest Bounding Rectangle

Implements an algorithm to find the smallest rectangle that can contain all points from a vector:
- Uses 20 randomly generated points
- Finds minimum and maximum X and Y coordinates
- Returns a `Rectangle` structure with top-left and bottom-right corners

**Key Learning**: Algorithm design, coordinate geometry, min/max finding in collections.

## Quick Start

### Method 1: Direct Compilation (Fastest)

#### Linux / macOS

```bash
# Clone or download the repository
cd project-directory

# Compile with g++
g++ -std=c++17 -Wall -Wextra -O2 -o main main.cpp

# Run the program
./main
```

#### Windows (Command Prompt with MinGW/GCC)

```cmd
REM Compile
g++ -std=c++17 -Wall -Wextra -O2 -o main.exe main.cpp

REM Run
main.exe
```

#### Windows (Visual Studio Developer Command Prompt)

```cmd
REM Compile with MSVC
cl /std:c++17 /EHsc /W4 /O2 main.cpp

REM Run
main.exe
```

### Method 2: Using CMake

#### Linux / macOS

```bash
# Create build directory
mkdir build && cd build

# Configure with CMake
cmake -DCMAKE_BUILD_TYPE=Release ..

# Build
cmake --build .

# Run
./bin/main
```

#### Windows

```cmd
REM Create build directory
mkdir build
cd build

REM Configure with CMake
cmake -G "Visual Studio 17 2022" -A x64 ..

REM Build
cmake --build . --config Release

REM Run
bin\Release\main.exe
```

## Building

### Build Types

- **Debug**: Full debug information, no optimization
  ```bash
  g++ -std=c++17 -g -O0 -o main main.cpp
  ```

- **Release**: Optimized build without debug info
  ```bash
  g++ -std=c++17 -O2 -o main main.cpp
  ```

- **With all warnings**:
  ```bash
  g++ -std=c++17 -Wall -Wextra -Wpedantic -O2 -o main main.cpp
  ```

### Using CMake

```bash
# Debug build
cmake -DCMAKE_BUILD_TYPE=Debug ..
cmake --build .

# Release build
cmake -DCMAKE_BUILD_TYPE=Release ..
cmake --build .
```

## Expected Output

When you run the program, you should see:

```
=== PROBLEM 1: Student Structure ===
After modifyByCopy - Original name: John, Copy name: John
After modifyByReference - Original name: John, Referenced student name: Modified
After modifyByPointer - Original name: John, Pointed student name: Modified

=== PROBLEM 2: Student Group Check ===
Group 1 - All on same semester: YES
Group 2 - All on same semester: NO

=== PROBLEM 3: Point Structure ===
Point 1: [ 3, 4 ]
Point 2: [ 0, 0 ]
Distance between points: 5
Point 1 after moving by (2, -1): [ 5, 3 ]

=== PROBLEM 4: Smallest Rectangle ===
Points in the collection: 20
Rectangle: Top-Left [ -3, 5 ]
           Bottom-Right [ 4.5, -3 ]
```

## Code Structure Explanation

### Task 1 - Understanding Parameter Passing

```cpp
void modifyByCopy(Student s)      // Receives copy - original safe
void modifyByReference(Student& s) // Receives reference - can modify original
void modifyByPointer(Student* s)   // Receives pointer - can modify original
```

**When to use each:**
- **By value**: When you need a local copy and don't want to affect the original
- **By reference**: When you want to modify the original or avoid copying large objects
- **By pointer**: Similar to reference, but allows nullptr and reassignment

### Task 2 - Vector Iteration Best Practices

```cpp
bool allStudentsOnSameSemester(const std::vector<StudentWithSemester>& students)
```

**Key points:**
- Use `const&` to avoid unnecessary copying of the vector
- Range-based for loop is cleaner than index-based iteration
- Early return optimization (return false immediately when mismatch found)

### Task 3 - Constructor and Methods

```cpp
Point(double xCoord, double yCoord) : x(xCoord), y(yCoord) {}
```

**Initialization list** (`: x(xCoord), y(yCoord)`) is more efficient than assignment in the constructor body.

### Task 4 - Algorithm Design

```cpp
std::numeric_limits<double>::max()    // Start with largest possible value for min search
std::numeric_limits<double>::lowest() // Start with smallest possible value for max search
```

This technique ensures the first real value will always update the min/max.

## Development Environment Setup

### Visual Studio Code

1. Install C/C++ extension (Microsoft)
2. Install CMake Tools extension
3. Configure `.vscode/tasks.json`:

```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "build",
            "type": "shell",
            "command": "g++",
            "args": [
                "-std=c++17",
                "-Wall",
                "-Wextra",
                "-g",
                "${file}",
                "-o",
                "${fileDirname}/main"
            ],
            "group": {
                "kind": "build",
                "isDefault": true
            }
        }
    ]
}
```

### CLion

- Open the project folder
- CLion will automatically detect CMakeLists.txt
- Press Shift+F10 to build and run

### Visual Studio

- File → Open → Folder → Select project directory
- Visual Studio will detect CMakeLists.txt
- Press F5 to build and run

## Compiler-Specific Notes

### GCC/G++

```bash
# Enable all warnings
g++ -std=c++17 -Wall -Wextra -Wpedantic main.cpp -o main

# Enable AddressSanitizer for memory error detection
g++ -std=c++17 -fsanitize=address -g main.cpp -o main

# Enable optimization
g++ -std=c++17 -O3 -march=native main.cpp -o main
```

### Clang

```bash
# Compile with Clang
clang++ -std=c++17 -Wall -Wextra main.cpp -o main

# Use libc++ instead of libstdc++
clang++ -std=c++17 -stdlib=libc++ main.cpp -o main
```

### MSVC

```cmd
REM Enable all warnings
cl /std:c++17 /W4 /EHsc main.cpp

REM Enable optimization
cl /std:c++17 /O2 /EHsc main.cpp

REM Enable multi-processor compilation
cl /std:c++17 /MP /EHsc main.cpp
```

## Troubleshooting

### Common Issues

**"g++ command not found":**
```bash
# Ubuntu/Debian
sudo apt-get install build-essential

# macOS
xcode-select --install

# Windows - Install MinGW or use Visual Studio
```

**"error: 'sqrt' is not a member of 'std'":**
```cpp
// Make sure you include <cmath>
#include <cmath>
```

**Linker errors on Windows:**
```cmd
REM Make sure you're using the correct compiler flags
cl /std:c++17 /EHsc main.cpp
```

**"Permission denied" when running ./main:**
```bash
chmod +x ./main
```

## Learning Outcomes

After studying this code, you will understand:

1. **Structures in C++**
   - How to define and use structures
   - Member functions vs free functions
   - Constructor initialization

2. **Parameter Passing**
   - Pass by value (copying)
   - Pass by reference (aliasing)
   - Pass by pointer (indirection)

3. **STL Containers**
   - Vector usage and iteration
   - Const correctness
   - Range-based for loops

4. **Algorithm Design**
   - Finding min/max in collections
   - Bounding box calculation
   - Distance computation

5. **C++17 Features**
   - Structured bindings potential
   - Auto type deduction
   - Modern initialization syntax

## Extending the Project

### Adding New Problems

To add a new problem to this project:

1. Add the new structure/function before `main()`
2. Add test code in `main()` with clear section headers
3. Update this README with problem description

### Modifying Existing Code

- Keep the comment format: `// task X - description`
- Maintain C++17 compatibility
- Add explanatory output to demonstrate functionality

## Additional Resources

### C++ Learning Materials

- [C++ Reference](https://en.cppreference.com/) - Complete C++ documentation
- [CPlusPlus.com](http://www.cplusplus.com/) - Tutorials and references
- [Compiler Explorer](https://godbolt.org/) - See compiled assembly online
- [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/) - Best practices

### Recommended Reading

- "The C++ Programming Language" by Bjarne Stroustrup
- "Effective Modern C++" by Scott Meyers
- "C++ Primer" by Stanley Lippman

## License

This project is provided as educational material for learning C++ fundamentals.

## Author

Educational C++ examples demonstrating structures, pointers, references, and algorithms.

---

**Note**: This project is designed for learning fundamental C++ concepts. The code prioritizes clarity and educational value over optimization.
