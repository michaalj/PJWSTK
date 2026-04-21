# C++ Advanced Problems: File System, Instruments & RPG Characters

## Overview

A comprehensive C++ project demonstrating advanced object-oriented programming concepts including file system operations, class hierarchies, polymorphism, inheritance, and game character design. This project covers five progressive problems focusing on real-world applications.

## Features

- File system operations using C++17 `<filesystem>` library
- Recursive directory traversal and tree printing
- Class inheritance and polymorphism
- Virtual functions and abstract base classes
- Enum classes for type-safe status representation
- RPG game mechanics implementation
- Dynamic polymorphism with instrument and character hierarchies

## Requirements

### Minimum Requirements

- **Compiler**: 
  - GCC 8.0+ / G++ 8.0+ (for C++17 filesystem support)
  - Clang 7.0+
  - MSVC 19.14+ (Visual Studio 2017+)
- **C++ Standard**: C++17 or higher
- **Operating System**: Windows 10+, Ubuntu 18.04+, macOS 10.15+

### Dependencies

- **Standard Library**: C++17 STL
  - `<iostream>` - input/output operations
  - `<string>` - string handling
  - `<vector>` - dynamic arrays
  - `<filesystem>` - file system operations
  - `<fstream>` - file stream operations

## Project Structure

```
project-root/
├── CMakeLists.txt             # CMake build configuration
├── README.md                  # This file
└── main.cpp                   # Main source file with all 5 tasks
```

## Task Descriptions

### Task 1: Recursive File Listing

Creates a function that **recursively lists all files** in a given directory and prints them to console.

**Features:**
- Recursive directory traversal
- File path printing with extensions
- Error handling for filesystem operations

**Key Learning:**
- C++17 `std::filesystem` library usage
- Recursive directory iteration
- File vs directory detection

**Function signature:**
```cpp
void listAllFilesRecursively(const std::string& folderPath)
```

---

### Task 2: Directory Tree Printing

Creates a function that **prints a complete directory tree** structure in a visual format.

**Features:**
- Tree-style visualization with ASCII art (`└──`, `├──`, `│`)
- Recursive directory structure display
- Proper indentation and branching

**Key Learning:**
- Recursive algorithms with state
- String manipulation for formatting
- Directory entry iteration

**Function signature:**
```cpp
void printDirectoryTree(const std::string& path, const std::string& prefix = "", bool isLast = true)
```

**Example output:**
```
└── project/
    ├── src/
    │   ├── main.cpp
    │   └── utils.cpp
    └── include/
        └── utils.h
```

---

### Task 3: Instrument Class Hierarchy

Creates a base **Instrument** class with polymorphic behavior and three derived classes: **Saxophone**, **Violin**, and **Piano**.

**Class Structure:**

**Base Class - Instrument:**
- Fields:
  - `string tuning` - instrument tuning
  - `vector<string> material` - materials used
- Methods:
  - `play(string song)` - plays a musical piece
  - `maintenance()` - performs instrument maintenance (virtual)
  - `printInfo()` - prints instrument information (pure virtual)

**Derived Classes:**
- **Saxophone**: "Cushions changed, mechanism oiled"
- **Violin**: "Strings changed and tuned"
- **Piano**: "Hammers attuned"

**Key Learning:**
- Class inheritance
- Virtual functions
- Pure virtual functions (abstract classes)
- Polymorphism through base class pointers
- Dynamic dispatch

---

### Task 4: RPG Character Base Class

Creates a **Character** class representing a basic RPG game character with attributes, status, and combat mechanics.

**Class Structure:**

**Fields:**
- `string name` - character name
- `int strength` - physical power attribute
- `int wisdom` - magical/mental attribute
- `int charisma` - social attribute
- `int hp` - health points
- `int level` - character level
- `CharacterStatus status` - current status (enum)

**Status Enum:**
```cpp
enum class CharacterStatus {
    NORMAL,
    CHARMED,
    UNCONCIOUS,
    DEAD
};
```

**Methods:**
- **Constructors:**
  - Default constructor (all attributes = 10)
  - Parameterized constructor with all attributes
- **Combat:**
  - `attack(Character& target)` - reduces target HP by 1, prints message
- **Status Management:**
  - `setStatus()`, `getStatus()`, `getStatusString()`
- **Information:**
  - `printInfo()` - displays all character information

**Key Learning:**
- Enum classes for type safety
- Default and parameterized constructors
- Object interaction (character attacks character)
- State management

---

### Task 5: Mage and Warrior Derived Classes

Extends the **Character** class with two specialized classes: **Mage** and **Warrior**.

**Mage Class:**
- **Inherits from:** Character
- **Special Method:**
  - `attack(Character& target)` - virtual override
    - Reduces HP based on wisdom and level
    - Uses "magic damage" instead of physical
  - `changeStatus(Character& target)`
    - Changes target's status to UNCONCIOUS
    - Demonstrates status manipulation

**Warrior Class:**
- **Inherits from:** Character
- **Special Method:**
  - `attack(Character& target)` - virtual override
    - Reduces HP based on strength and level
    - Higher damage than base Character
  - `reduceHP(int amount, int targetLevel, int targetStrength)`
    - Custom damage reduction with defense calculation

**Key Learning:**
- Method overriding
- Virtual function polymorphism
- Specialized behavior in derived classes
- Different combat mechanics per class type

---

## Quick Start

### Method 1: Direct Compilation (Fastest)

#### Linux / macOS

```bash
# Navigate to project directory
cd project-directory

# Compile with g++ (requires C++17 filesystem support)
g++ -std=c++17 -Wall -Wextra -O2 -o main main.cpp

# Run the program
./main
```

#### Windows (MinGW/GCC)

```cmd
REM Compile
g++ -std=c++17 -Wall -Wextra -O2 -o main.exe main.cpp

REM Run
main.exe
```

#### Windows (MSVC)

```cmd
REM Compile with MSVC
cl /std:c++17 /EHsc /W4 /O2 main.cpp

REM Run
main.exe
```

### Method 2: Using CMake

```bash
# Create build directory
mkdir build && cd build

# Configure
cmake -DCMAKE_BUILD_TYPE=Release ..

# Build
cmake --build .

# Run
./bin/main
```

## Expected Output

### Task 1 Output
```
=== PROBLEM 1: List All Files Recursively ===
Listing files in current directory:
./file1.txt
./src/main.cpp
./include/header.h
...
```

### Task 2 Output
```
=== PROBLEM 2: Print Directory Tree ===
Directory tree structure:
└── .
    ├── main.cpp
    ├── CMakeLists_problems.txt
    └── README_PROBLEMS.md
```

### Task 3 Output
```
=== PROBLEM 3: Instrument Class Hierarchy ===
Playing musical piece: Symphony No. 5
Cushions changed, mechanism oiled
Saxophone - strings changed and tuned
---
Playing musical piece: Symphony No. 5
Strings changed and tuned
Violin - strings changed and tuned
---
Playing musical piece: Symphony No. 5
Hammers attuned
Piano - hammers attuned
---
```

### Task 4 Output
```
=== PROBLEM 4: RPG Character Class ===
Character: Hero
  HP: 100 | Level: 5
  STR: 15 | WIS: 12 | CHA: 14
  Status: NORMAL

Character: Goblin
  HP: 50 | Level: 3
  STR: 8 | WIS: 6 | CHA: 5
  Status: NORMAL

Goblin took 20 damage. HP: 30
Hero attacked Goblin with fist! Damage: 20
...
```

### Task 5 Output
```
=== PROBLEM 5: Mage and Warrior Classes ===
Initial states:
Character: Gandalf
  HP: 80 | Level: 10
  STR: 6 | WIS: 20 | CHA: 15
  Status: NORMAL

Combat sequence:
Orc took 40 damage. HP: 40
Gandalf cast a spell on Orc! Magic damage: 40
Orc took 50 damage. HP: -10
Orc has died!
Aragorn attacked Orc with sword! Physical damage: 50
...
```

## Building Options

### Debug Build
```bash
g++ -std=c++17 -g -O0 -Wall -Wextra -o main main.cpp
```

### Release Build with Optimizations
```bash
g++ -std=c++17 -O3 -DNDEBUG -o main main.cpp
```

### With All Warnings
```bash
g++ -std=c++17 -Wall -Wextra -Wpedantic -Werror -o main main.cpp
```

## Code Structure Explanation

### Task 1 & 2 - Filesystem Operations

```cpp
namespace fs = std::filesystem;

// Iterate through all entries recursively
for (const auto& entry : fs::recursive_directory_iterator(folderPath)) {
    if (entry.is_regular_file()) {
        std::cout << entry.path().string() << std::endl;
    }
}
```

**Key points:**
- `std::filesystem` namespace provides cross-platform file operations
- `recursive_directory_iterator` handles subdirectories automatically
- `is_regular_file()` distinguishes files from directories

### Task 3 - Virtual Functions and Polymorphism

```cpp
class Instrument {
public:
    virtual void maintenance() const {
        std::cout << "Instrument fixed!" << std::endl;
    }
    virtual void printInfo() const = 0;  // Pure virtual
};

class Saxophone : public Instrument {
public:
    void maintenance() const override {
        std::cout << "Cushions changed, mechanism oiled" << std::endl;
    }
};

// Using polymorphism
std::vector<Instrument*> instruments;
instruments.push_back(new Saxophone());
instruments[0]->maintenance();  // Calls Saxophone::maintenance()
```

**Key points:**
- `virtual` enables runtime polymorphism
- `= 0` makes a function pure virtual (abstract)
- `override` explicitly marks overridden methods
- Base class pointers enable polymorphic behavior

### Task 4 & 5 - Enum Classes and Inheritance

```cpp
enum class CharacterStatus {
    NORMAL,
    CHARMED,
    UNCONCIOUS,
    DEAD
};

class Character {
protected:  // Accessible in derived classes
    CharacterStatus status;
    
public:
    virtual void attack(Character& target) {
        int damage = strength + level;
        target.takeDamage(damage);
    }
};

class Mage : public Character {
public:
    void attack(Character& target) override {
        int magicDamage = wisdom + level * 2;
        target.takeDamage(magicDamage);
    }
};
```

**Key points:**
- `enum class` provides type-safe enumerations
- `protected` members accessible in derived classes
- Virtual function overriding changes behavior
- Each class implements unique combat logic

## Development Environment Setup

### Visual Studio Code

1. Install C/C++ extension
2. Configure tasks.json:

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
            ]
        }
    ]
}
```

### CLion

- Open project folder
- CLion auto-detects CMakeLists.txt
- Press Shift+F10 to build and run

### Visual Studio

- File → Open → Folder
- Auto-detects CMakeLists.txt
- Press F5 to build and run

## Compiler-Specific Notes

### GCC/G++ (Linux/macOS)

```bash
# Standard compilation
g++ -std=c++17 -Wall -Wextra main.cpp -o main

# With filesystem library (older GCC versions)
g++ -std=c++17 -Wall -Wextra main.cpp -lstdc++fs -o main

# Enable sanitizers
g++ -std=c++17 -fsanitize=address -g main.cpp -o main
```

### Clang

```bash
# Standard compilation
clang++ -std=c++17 -Wall -Wextra main.cpp -o main

# With libc++
clang++ -std=c++17 -stdlib=libc++ main.cpp -o main
```

### MSVC (Windows)

```cmd
REM Standard compilation
cl /std:c++17 /EHsc /W4 main.cpp

REM With optimizations
cl /std:c++17 /O2 /EHsc main.cpp

REM Multi-threaded compilation
cl /std:c++17 /MP /EHsc main.cpp
```

## Troubleshooting

### "filesystem: No such file or directory"

**Older GCC versions (< 9.0) require explicit linking:**
```bash
g++ -std=c++17 main.cpp -lstdc++fs -o main
```

### "undefined reference to std::filesystem"

**Link filesystem library:**
```bash
g++ -std=c++17 main.cpp -lstdc++fs -o main
```

### Permission denied when listing files

**Ensure you have read permissions for the directory:**
```bash
chmod +r folder_name
```

### Windows: "error C2039: 'filesystem' is not a member of 'std'"

**Use Visual Studio 2017 15.7 or later, or update MSVC:**
```cmd
cl /std:c++17 /EHsc main.cpp
```

## Learning Outcomes

After studying this code, you will understand:

1. **File System Operations**
   - C++17 `std::filesystem` library
   - Recursive directory traversal
   - Path manipulation
   - Error handling for I/O operations

2. **Object-Oriented Programming**
   - Class inheritance
   - Virtual functions and polymorphism
   - Abstract base classes (pure virtual)
   - Method overriding

3. **Advanced C++ Features**
   - Enum classes for type safety
   - Protected members
   - Virtual destructors
   - Dynamic dispatch

4. **Design Patterns**
   - Template Method pattern (base class defines structure)
   - Strategy pattern (different attack implementations)
   - Factory pattern potential (creating instruments/characters)

5. **Game Development Concepts**
   - Character attributes and stats
   - Status effects
   - Combat mechanics
   - Damage calculation

## Extending the Project

### Adding New Instruments

```cpp
class Guitar : public Instrument {
public:
    Guitar() : Instrument("EADGBE", {"wood", "steel strings"}) {}
    
    void maintenance() const override {
        std::cout << "Strings replaced, frets cleaned" << std::endl;
    }
    
    void printInfo() const override {
        std::cout << "Guitar - ready to rock!" << std::endl;
    }
};
```

### Adding New Character Classes

```cpp
class Rogue : public Character {
public:
    Rogue() : Character("Rogue", 14, 12, 16, 100, 1) {}
    
    void attack(Character& target) override {
        int criticalDamage = (strength + charisma) * 2;
        target.takeDamage(criticalDamage);
        std::cout << name << " backstabbed " << target.getName() << "!" << std::endl;
    }
};
```

## Additional Resources

### C++ References
- [C++17 Filesystem](https://en.cppreference.com/w/cpp/filesystem)
- [Virtual Functions](https://en.cppreference.com/w/cpp/language/virtual)
- [Enum Class](https://en.cppreference.com/w/cpp/language/enum)

### Recommended Reading
- "Effective C++" by Scott Meyers
- "Design Patterns" by Gang of Four
- "Game Programming Patterns" by Robert Nystrom

## License

Educational material for learning C++ object-oriented programming, file system operations, and game development concepts.

## Notes

- All code uses C++17 features
- Comment format: `// task X - description`
- Designed for clarity and educational value
- Demonstrates real-world programming patterns
- Cross-platform compatible

---

**Educational Focus**: This project emphasizes practical application of OOP principles, file system operations, and game mechanics in C++.
