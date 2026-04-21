# C++ Person Class and Linked List Implementation

## Overview

A C++ project demonstrating advanced class design with friend relationships and custom data structure implementation. This project includes two problems: a Person class with social network-like friend management, and a singly linked list implementation from scratch.

## Features

- Static class members for automatic ID assignment
- Friend relationship management (bidirectional)
- Friends-of-friends algorithm
- Singly linked list with custom Node structure
- Dynamic memory management
- Duplicate prevention in linked list
- Complete list operations (add, size, clear, print)

## Requirements

### Minimum Requirements

- **Compiler**: 
  - GCC 7.0+ / G++ 7.0+
  - Clang 5.0+
  - MSVC 19.14+ (Visual Studio 2017+)
- **C++ Standard**: C++17
- **Operating System**: Windows 10+, Ubuntu 18.04+, macOS 10.13+

### Dependencies

- **Standard Library**: C++17 STL
  - `<iostream>` - input/output operations
  - `<string>` - string handling
  - `<vector>` - dynamic arrays

## Project Structure

```
project-root/
├── CMakeLists.txt             # CMake build configuration
├── README.md                  # This file
└── main.cpp                   # Main source file with both tasks
```

## Problem Descriptions

### Task 1: Person Class with Friend Management

Creates a **Person** class that manages friend relationships similar to a social network.

#### Class Structure

**Fields:**
- `static size_t ID` - class-level counter for automatic ID assignment
- `std::string name` - person's name
- `size_t id` - unique identifier
- `std::vector<const Person*> friends` - list of friend pointers

**Constructors:**
- Default constructor - creates person with "Unknown" name
- Parameterized constructor - accepts name

#### Methods

**1. `void makeFriends(Person& p)`**
- Creates bidirectional friendship between this person and person `p`
- Adds `p` to this person's friends list
- Adds this person to `p`'s friends list
- Prevents duplicate friendships
- Does NOT add if already friends

**2. `void listOfFriends() const`**
- Prints list of direct friends
- Format: `"Friends of [name]'s friends -> [friend1](id) [friend2](id) ..."`

**3. `vector<const Person*> friendsOfFriends() const`**
- Returns vector of friends of friends (excluding self)
- Algorithm:
  1. Iterate through each direct friend
  2. For each friend, iterate through their friends
  3. Add to result if not self and not already in result
- Removes duplicates automatically

**4. `string info() const`**
- Returns formatted string describing person
- Format: `"Person: [name] (ID: [id])"`
- Uses `std::to_string` for conversion

#### Key Learning Points

- **Static members**: Shared across all instances
- **Pointers in containers**: `vector<const Person*>` for indirect relationships
- **Bidirectional relationships**: Changes affect both objects
- **Const correctness**: Methods that don't modify state marked `const`
- **Algorithm design**: Friends-of-friends requires nested iteration

---

### Task 2: Singly Linked List Implementation

Creates a singly linked list data structure from scratch using a **Node** structure.

#### Node Structure

```cpp
struct Node {
    int data;
    Node* next;
    
    Node(int val) : data(val), next(nullptr) {}
};
```

**Fields:**
- `int data` - the value stored in the node
- `Node* next` - pointer to the next node (nullptr if last)

#### Functions

**1. `bool add(Node*& head, int data)`**
- Adds a new node to the end of the list
- **Returns `true`** if element was added
- **Returns `false`** if element already exists (duplicate prevention)
- Takes head by reference to allow modification
- Algorithm:
  1. Check if value already exists in list
  2. If exists, return false
  3. Create new node
  4. If list empty, set as head
  5. Otherwise, traverse to end and append

**2. `size_t size(const Node* head)`**
- Returns the number of nodes in the list
- Takes const pointer (doesn't modify)
- Traverses entire list counting nodes

**3. `void clear(Node*& head)`**
- Deletes all nodes and frees memory
- Takes head by reference to set it to nullptr
- Algorithm:
  1. While head is not nullptr
  2. Save current head
  3. Move head to next
  4. Delete saved node

**4. `void printList(const Node* head)`**
- Prints all elements space-separated
- Format: `"1 4 3 5"`
- Traverses list and outputs each data value

#### Key Learning Points

- **Dynamic memory**: `new` and `delete` for node creation/destruction
- **Pointer manipulation**: Understanding `->` operator
- **Reference parameters**: `Node*& head` allows function to modify the pointer
- **Memory leaks**: Importance of `clear()` function
- **Duplicate prevention**: Checking before insertion

---

## Quick Start

### Compilation

#### Linux / macOS

```bash
# Compile
g++ -std=c++17 -Wall -Wextra -O2 -o main main.cpp

# Run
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
REM Compile
cl /std:c++17 /EHsc /W4 /O2 main.cpp

REM Run
main.exe
```

---

## Expected Output

### Task 1 Output

```
=== PROBLEM 1: Person Class with Friends ===

Friends lists:
Friends of John's friends -> Mary(3) Bob(6) Eve(7) 

Friends of John's friends:
Person: Eve (ID: 7)
Person: Jill (ID: 5)
Person: Bob (ID: 6)
Person: Mary (ID: 3)
Person: Kitty (ID: 4)
```

**Explanation:**
- John's direct friends: Mary, Bob, Eve
- Mary's friends: John, Eve
- Bob's friends: John, Jill, Eve
- Eve's friends: John, Mary, Kitty
- Friends of John's friends (excluding John): Jill, Kitty (and duplicates removed)

### Task 2 Output

```
=== PROBLEM 2: Singly Linked List with Node ===
1 added
4 added
1 NOT added
3 added
5 added
Size of the list: 4
1 4 3 5
```

**Explanation:**
- Trying to add: [1, 4, 1, 3, 5]
- Second `1` is rejected (duplicate)
- Final list: [1, 4, 3, 5]
- Size: 4 elements

---

## Code Structure Explanation

### Task 1 - Static Members

```cpp
class Person {
private:
    static size_t ID;  // Shared across all instances
    size_t id;
    
public:
    Person() : id(++ID) {}  // Pre-increment to start from 1
};

// Must define static member outside class
size_t Person::ID(1);
```

**Key points:**
- Static members belong to the class, not instances
- Must be defined outside class definition
- `++ID` increments before assignment (IDs start at 2, 3, 4...)
- Initialization with `(1)` sets starting value

### Task 1 - Friend Relationships

```cpp
void makeFriends(Person& p) {
    // Check if already friends
    bool alreadyFriends = false;
    for (const auto* friendPtr : friends) {
        if (friendPtr->id == p.id) {
            alreadyFriends = true;
            break;
        }
    }
    
    if (!alreadyFriends) {
        friends.push_back(&p);      // Add p to my friends
        p.friends.push_back(this);  // Add me to p's friends
    }
}
```

**Key points:**
- Takes non-const reference (need to modify `p`)
- Checks for existing friendship before adding
- Bidirectional relationship (`&p` and `this`)
- Uses pointers to avoid copying Person objects

### Task 2 - Linked List Node Management

```cpp
bool add(Node*& head, int data) {
    // Check for duplicates first
    Node* current = head;
    while (current != nullptr) {
        if (current->data == data) {
            return false;  // Already exists
        }
        current = current->next;
    }
    
    // Create and add new node
    Node* newNode = new Node(data);
    if (head == nullptr) {
        head = newNode;  // Empty list
    } else {
        // Find last node
        current = head;
        while (current->next != nullptr) {
            current = current->next;
        }
        current->next = newNode;
    }
    return true;
}
```

**Key points:**
- `Node*& head` - reference to pointer, allows modification
- Check entire list before adding (duplicate prevention)
- `new Node(data)` - dynamic allocation
- Must traverse to end to append

### Memory Management

```cpp
void clear(Node*& head) {
    while (head != nullptr) {
        Node* temp = head;    // Save current
        head = head->next;    // Move to next
        delete temp;          // Free memory
    }
}
```

**Key points:**
- Save pointer before moving head
- Delete after moving (avoid dangling pointer)
- Sets head to nullptr when done
- Prevents memory leaks

---

## Building Options

### Debug Build
```bash
g++ -std=c++17 -g -O0 -Wall -Wextra -o main main.cpp
```

### Release Build
```bash
g++ -std=c++17 -O2 -DNDEBUG -o main main.cpp
```

### With Memory Sanitizer (detect leaks)
```bash
g++ -std=c++17 -fsanitize=address -g -o main main.cpp
./main
```

### With Valgrind (Linux)
```bash
g++ -std=c++17 -g -o main main.cpp
valgrind --leak-check=full ./main
```

---

## Development Environment Setup

### Visual Studio Code

Create `.vscode/tasks.json`:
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

- Open project folder
- CLion auto-configures for C++ files
- Press Shift+F10 to build and run

### Visual Studio

- File → New → Project from Existing Code
- Select C++ project type
- Add source file
- Press F5 to build and run

---

## Common Pitfalls and Solutions

### Task 1 Pitfalls

**Issue: Friends not added bidirectionally**
```cpp
// WRONG
void makeFriends(Person& p) {
    friends.push_back(&p);  // Only one direction!
}

// CORRECT
void makeFriends(Person& p) {
    friends.push_back(&p);
    p.friends.push_back(this);  // Both directions
}
```

**Issue: Static ID not initialized**
```cpp
// WRONG - Compiler error
class Person {
    static size_t ID;
};

// CORRECT - Must define outside class
size_t Person::ID(1);
```

### Task 2 Pitfalls

**Issue: Memory leak when clearing list**
```cpp
// WRONG - Loses all nodes except first
void clear(Node*& head) {
    delete head;
    head = nullptr;
}

// CORRECT - Deletes all nodes
void clear(Node*& head) {
    while (head != nullptr) {
        Node* temp = head;
        head = head->next;
        delete temp;
    }
}
```

**Issue: Dangling pointer after deletion**
```cpp
// WRONG - head points to deleted memory
void clear(Node*& head) {
    delete head;
    // head still has old value!
}

// CORRECT
void clear(Node*& head) {
    while (head != nullptr) {
        Node* temp = head;
        head = head->next;  // Move first
        delete temp;        // Then delete
    }
}
```

---

## Extending the Project

### Task 1 Extensions

**Add friendship removal:**
```cpp
void removeFriend(Person& p) {
    // Remove p from my friends
    friends.erase(
        std::remove_if(friends.begin(), friends.end(),
            [&p](const Person* f) { return f->id == p.id; }),
        friends.end()
    );
    
    // Remove me from p's friends
    p.friends.erase(
        std::remove_if(p.friends.begin(), p.friends.end(),
            [this](const Person* f) { return f->id == this->id; }),
        p.friends.end()
    );
}
```

**Add degree of separation calculator:**
```cpp
int degreeOfSeparation(const Person& target) const {
    // BFS algorithm to find shortest path
    // Returns number of hops to reach target
}
```

### Task 2 Extensions

**Add delete specific value:**
```cpp
bool remove(Node*& head, int data) {
    if (head == nullptr) return false;
    
    if (head->data == data) {
        Node* temp = head;
        head = head->next;
        delete temp;
        return true;
    }
    
    Node* current = head;
    while (current->next != nullptr) {
        if (current->next->data == data) {
            Node* temp = current->next;
            current->next = temp->next;
            delete temp;
            return true;
        }
        current = current->next;
    }
    return false;
}
```

**Add sorted insertion:**
```cpp
bool addSorted(Node*& head, int data) {
    // Insert in sorted order
    Node* newNode = new Node(data);
    
    if (head == nullptr || head->data >= data) {
        newNode->next = head;
        head = newNode;
        return true;
    }
    
    Node* current = head;
    while (current->next != nullptr && current->next->data < data) {
        current = current->next;
    }
    
    newNode->next = current->next;
    current->next = newNode;
    return true;
}
```

---

## Learning Outcomes

After studying this code, you will understand:

1. **Static Class Members**
   - Class-level vs instance-level data
   - Initialization outside class definition
   - Automatic ID generation pattern

2. **Pointer Management**
   - Storing pointers in containers
   - `this` pointer usage
   - Reference to pointer (`Type*&`)

3. **Data Structures**
   - Linked list implementation from scratch
   - Node-based structures
   - Traversal algorithms

4. **Memory Management**
   - Dynamic allocation with `new`
   - Proper cleanup with `delete`
   - Avoiding memory leaks
   - Dangling pointer prevention

5. **Algorithm Design**
   - Duplicate detection
   - Graph traversal (friends network)
   - List operations (add, remove, traverse)

6. **C++ Best Practices**
   - Const correctness
   - Initialization lists
   - Range-based for loops
   - Reference parameters

---

## Additional Resources

### Documentation
- [C++ Static Members](https://en.cppreference.com/w/cpp/language/static)
- [C++ Pointers](https://en.cppreference.com/w/cpp/language/pointer)
- [Dynamic Memory](https://en.cppreference.com/w/cpp/memory/new)
- [Linked Lists](https://en.wikipedia.org/wiki/Linked_list)

### Recommended Reading
- "Data Structures and Algorithm Analysis in C++" by Mark Allen Weiss
- "C++ Primer" by Stanley Lippman
- "Effective C++" by Scott Meyers

---

## License

Educational material for learning C++ class design, memory management, and data structures.

## Notes

- Comment format: `// task X - description`
- All code uses C++17 standard
- Tested on GCC 8.0+, Clang 7.0+, MSVC 19.14+
- Designed for clarity and educational value

---

**Focus Areas**: Static members, pointer management, linked list implementation, bidirectional relationships, memory management.
