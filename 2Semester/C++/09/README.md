# C++ Operator Overloading: Resistor and Student Classes

## Overview

A comprehensive C++ project demonstrating advanced operator overloading techniques with two practical examples: a Resistor class for electrical calculations and an extended Student class with semester management. This project covers arithmetic, comparison, increment/decrement, stream insertion, and function call operators.

## Features

- Complete operator overloading implementation
- Arithmetic operators (+, *)
- Increment/decrement operators (++, --)
- Comparison operators (==, !)
- Stream insertion operator (<<)
- Function call operator ()
- Friend functions for stream operators
- Pre-increment vs post-increment distinction
- Const correctness in operator implementations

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
└── main.cpp                   # Main source file
```

## Problem Descriptions

### Task 1: Resistor Class with Operator Overloading

Creates a **Resistor** class representing an electrical resistor with resistance value in ohms.

#### Class Structure

**Fields:**
- `double resistance` - resistance value in ohms (private)

**Constructors:**
- Default constructor - initializes resistance to 0
- Parameterized constructor - accepts resistance value

**Methods:**
- `void setValue(double r)` - sets resistance value
- `double r() const` - returns current resistance value
- `void modifyValue(double modification)` - modifies resistance by adding value

#### Operator Overloading

**1. `operator+` (Addition)**
```cpp
Resistor operator+(const Resistor& other) const
```
- Returns new Resistor with sum of two resistances
- Represents resistors in **series** (R_total = R1 + R2)
- Binary operator, member function
- Const because it doesn't modify either operand

**Usage:**
```cpp
Resistor r1(3), r2(6);
Resistor r3 = r1 + r2;  // r3.resistance = 9
```

**2. `operator*` (Multiplication by integer)**
```cpp
Resistor operator*(int multiplier) const
```
- Returns new Resistor with resistance multiplied by integer
- Represents multiple identical resistors in series
- Binary operator, member function
- Note: Only Resistor * int, not int * Resistor

**Usage:**
```cpp
Resistor r1(3);
Resistor r2 = r1 * 2;  // r2.resistance = 6
```

**3. `operator--` (Pre-decrement)**
```cpp
Resistor operator--()
```
- Decreases resistance by 1, but for similar purpose indicator
- Returns reference to *this
- No parameters (pre-decrement)
- Modifies the object

**Usage:**
```cpp
Resistor r(10);
--r;  // r.resistance = 9
```

**4. `operator()` (Function call operator)**
```cpp
Resistor operator()(double r)
```
- Creates and returns new Resistor with specified resistance
- Allows object to be used like a function
- Can be used for factory-like behavior

**Usage:**
```cpp
Resistor factory;
Resistor r = factory(15);  // Creates Resistor with 15 ohms
```

**5. `operator<<` (Stream insertion - friend function)**
```cpp
friend std::ostream& operator<<(std::ostream& os, const Resistor& r)
```
- Outputs resistance value to stream
- Friend function (not member)
- Returns reference to ostream for chaining
- Takes Resistor by const reference

**Usage:**
```cpp
Resistor r(9.5);
std::cout << r;  // Outputs: 9.5
```

#### Key Learning Points

- **Return by value vs reference**: `operator+` returns new object, `operator--` returns reference
- **Const member functions**: Operators that don't modify state
- **Friend functions**: Stream operators need access to private members
- **Function call operator**: Enables object to act like a function

---

### Task 2: Student Class with Operators

Extends the Student structure with a **semester** field and comprehensive operator overloading.

#### Class Structure

**Fields:**
- `std::string name` - student's first name
- `std::string surname` - student's last name
- `int studentNumber` - unique identifier
- `int semester` - current semester (1-7 normal, >7 exceeds)

**Constructors:**
- Default constructor - initializes with default values
- Parameterized constructor - accepts all fields

#### Operator Overloading

**1. `operator++` (Pre-increment)**
```cpp
Student& operator++()
```
- Increments semester by 1
- Returns reference to *this
- Modifies the object and returns it
- Can be chained: `++++student`

**Usage:**
```cpp
Student s("John", "Doe", 123, 1);
++s;  // semester becomes 2
Student& ref = ++s;  // semester becomes 3, ref points to s
```

**2. `operator++` (Post-increment)**
```cpp
Student operator++(int)
```
- Increments semester by 1
- Returns **copy** of original object (before increment)
- `int` parameter distinguishes from pre-increment (dummy parameter)
- Cannot be chained the same way

**Usage:**
```cpp
Student s("John", "Doe", 123, 1);
Student old = s++;  // old.semester = 1, s.semester = 2
```

**Difference between pre and post increment:**
```cpp
Student s(1);

++s;    // Returns: Student with semester 2
        // s.semester = 2

s++;    // Returns: Student with semester 2 (copy before increment)
        // s.semester = 3
```

**3. `operator==` (Equality comparison)**
```cpp
bool operator==(const Student& other) const
```
- Compares two students for equality
- Checks: name, surname, and studentNumber
- **Does NOT check semester** (same person, different semester)
- Returns `true` if all three fields match

**Usage:**
```cpp
Student s1("John", "Doe", 123, 3);
Student s2("John", "Doe", 123, 5);
bool same = (s1 == s2);  // true - same person, different semester
```

**4. `operator!` (Logical negation)**
```cpp
bool operator!() const
```
- Checks if student exceeded normal study period
- Returns `true` if semester > 7
- Unary operator
- Can be used in conditionals

**Usage:**
```cpp
Student s("John", "Doe", 123, 8);
if (!s) {
    std::cout << "Student exceeded 7 semesters!" << std::endl;
}
```

**5. `operator<<` (Stream insertion - friend function)**
```cpp
friend std::ostream& operator<<(std::ostream& os, const Student& s)
```
- Outputs student information to stream
- Format: "Student: [name] [surname] (ID: [number], Semester: [sem])"
- Friend function for access to private members
- Returns ostream reference for chaining

**Usage:**
```cpp
Student s("John", "Doe", 12345, 3);
std::cout << s;  
// Output: Student: John Doe (ID: 12345, Semester: 3)
```

#### Key Learning Points

- **Pre vs Post increment**: Different return types and semantics
- **Dummy int parameter**: Distinguishes post-increment
- **Equality semantics**: What makes two objects "equal"
- **Boolean operators**: Using `operator!` for state checking
- **Stream operators**: Formatting output elegantly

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
=== PROBLEM 1: Resistor Class with Operator Overloading ===
r1 resistance: 3 ohms
r2 resistance: 6 ohms

Testing operators:
(r1 + r2) = 9 ohms
(r1 + r2) * 2 = 18 ohms

Testing decrement operator:
r3 before decrement: 10 ohms
r3 after --r3: 9 ohms

Testing function call operator:
r5 created with r4(15): 15 ohms
```

### Task 2 Output

```
=== PROBLEM 2: Student Class with Operators ===

Initial students:
Student: John Doe (ID: 12345, Semester: 3)

Testing pre-increment (++s1):
Before: Student: John Doe (ID: 12345, Semester: 3)
After ++s1: Student: John Doe (ID: 12345, Semester: 4)

Testing post-increment (s2++):
Before: Student: Jane Smith (ID: 67890, Semester: 5)
After s2++: Student: Jane Smith (ID: 67890, Semester: 6)
Returned value: Student: Jane Smith (ID: 67890, Semester: 5)

Testing equality operator (==):
s1 == s3 (same name, surname, number): true
s1 == s2 (different): false

Testing negation operator (!):
!s1 (semester 4 > 7): false
!s3 (semester 8 > 7): true
```

---

## Code Structure Explanation

### Task 1 - Arithmetic Operators

```cpp
class Resistor {
public:
    // Addition operator - returns new object
    Resistor operator+(const Resistor& other) const {
        return Resistor(this->resistance + other.resistance);
    }
    
    // Multiplication operator - returns new object
    Resistor operator*(int multiplier) const {
        return Resistor(this->resistance * multiplier);
    }
};
```

**Key points:**
- Both are `const` member functions (don't modify operands)
- Both return **new objects** (temporary)
- Left operand is `*this`, right is parameter
- Use initialization instead of default construction + assignment

### Task 1 - Stream Operator (Friend Function)

```cpp
class Resistor {
    friend std::ostream& operator<<(std::ostream& os, const Resistor& r) {
        os << r.resistance;  // Can access private member
        return os;           // Return for chaining
    }
};

// Usage:
std::cout << r1 << " ohms" << std::endl;  // Chaining works
```

**Why friend?**
- Not a member function (left operand is `ostream`, not `Resistor`)
- Needs access to private `resistance` member
- Alternative: Use public getter, but friend is more elegant

**Why return `ostream&`?**
- Enables chaining: `cout << r1 << r2 << endl`
- Returns reference to same stream (no copying)

### Task 2 - Pre vs Post Increment

```cpp
class Student {
public:
    // Pre-increment: ++obj
    Student& operator++() {
        ++semester;      // Increment first
        return *this;    // Return reference to self
    }
    
    // Post-increment: obj++
    Student operator++(int) {  // int is dummy parameter
        Student temp = *this;  // Save current state
        semester++;            // Increment
        return temp;           // Return old state
    }
};
```

**Comparison:**
| Aspect | Pre-increment (`++obj`) | Post-increment (`obj++`) |
|--------|------------------------|--------------------------|
| When | Increment first | Increment after |
| Returns | Reference to modified object | Copy of original |
| Efficiency | More efficient (no copy) | Less efficient (copy created) |
| Parameter | No parameter | `int` dummy parameter |
| Chaining | Can chain: `++++obj` | Cannot chain same way |

**Usage recommendations:**
- Prefer **pre-increment** when return value not needed
- Use **post-increment** only when old value needed
- In loops, `++i` is slightly more efficient than `i++`

### Task 2 - Equality Operator

```cpp
bool operator==(const Student& other) const {
    return (this->name == other.name && 
            this->surname == other.surname && 
            this->studentNumber == other.studentNumber);
    // Note: semester not compared!
}
```

**Design decision:**
- Compares **identity** (who the person is)
- Not **state** (what semester they're in)
- Same student in different semesters is still same person

**Alternative design:**
```cpp
// If you want to compare all fields:
bool operator==(const Student& other) const {
    return (name == other.name && 
            surname == other.surname && 
            studentNumber == other.studentNumber &&
            semester == other.semester);
}
```

### Task 2 - Negation Operator

```cpp
bool operator!() const {
    return semester > 7;
}

// Usage in conditionals:
if (!student) {
    // Student exceeded normal study period
}
```

**Why `operator!` instead of named method?**
- More idiomatic in conditional expressions
- Shorter syntax
- Consistent with built-in types (`if (!flag)`)

**Alternative designs:**
```cpp
// Named method approach:
bool hasExceededDuration() const {
    return semester > 7;
}

// Usage:
if (student.hasExceededDuration()) { ... }
```

---

## Operator Overloading Best Practices

### 1. Return Types

| Operator Type | Return Type | Reason |
|---------------|-------------|--------|
| Arithmetic (+, -, *, /) | New object by value | Creates result object |
| Pre-increment/decrement | Reference (`Type&`) | Returns modified object |
| Post-increment/decrement | Object by value | Returns old state |
| Comparison (==, !=, <, >) | `bool` | True/false result |
| Stream insertion (<<, >>) | Stream reference | Enables chaining |

### 2. Const Correctness

```cpp
// Operators that don't modify object should be const:
Type operator+(const Type& other) const;  // ✓ Correct
bool operator==(const Type& other) const; // ✓ Correct
Type& operator++();                       // ✓ Correct (modifies)

// Parameters should be const& when not modified:
Type operator+(const Type& other) const;  // ✓ Correct
Type operator+(Type other) const;         // ✗ Inefficient (copy)
```

### 3. Member vs Friend vs Free Function

**Member function:**
```cpp
class Type {
    Type operator+(const Type& other) const { ... }
};
// Usage: a + b  (a is *this, b is parameter)
```

**Friend function:**
```cpp
class Type {
    friend Type operator+(const Type& a, const Type& b) { ... }
};
// Usage: a + b  (both are parameters)
// Needed for: stream operators, when left operand is not your class
```

**Free function (non-friend):**
```cpp
Type operator+(const Type& a, const Type& b) {
    return Type(a.getValue() + b.getValue());
}
// Only if all needed members are public
```

### 4. Symmetry

```cpp
// Problem: Only Resistor * int works
Resistor operator*(int multiplier) const;

// Solution: Add free function for int * Resistor
Resistor operator*(int multiplier, const Resistor& r) {
    return r * multiplier;  // Reuse member function
}

// Now both work:
r * 2  // ✓
2 * r  // ✓
```

---

## Common Operator Overloading Patterns

### Pattern 1: Arithmetic Operators

```cpp
class Type {
    Type operator+(const Type& other) const {
        Type result;
        result.value = this->value + other.value;
        return result;
    }
    
    Type& operator+=(const Type& other) {
        this->value += other.value;
        return *this;
    }
};

// Implement + in terms of +=:
Type operator+(const Type& lhs, const Type& rhs) {
    Type result = lhs;
    result += rhs;
    return result;
}
```

### Pattern 2: Comparison Operators

```cpp
class Type {
    bool operator==(const Type& other) const {
        return this->value == other.value;
    }
    
    bool operator!=(const Type& other) const {
        return !(*this == other);  // Implement using ==
    }
    
    bool operator<(const Type& other) const {
        return this->value < other.value;
    }
    
    bool operator>(const Type& other) const {
        return other < *this;  // Implement using <
    }
    
    bool operator<=(const Type& other) const {
        return !(other < *this);  // Implement using <
    }
    
    bool operator>=(const Type& other) const {
        return !(*this < other);  // Implement using <
    }
};
```

### Pattern 3: Stream Operators

```cpp
class Type {
    friend std::ostream& operator<<(std::ostream& os, const Type& obj) {
        os << obj.privateField;
        return os;
    }
    
    friend std::istream& operator>>(std::istream& is, Type& obj) {
        is >> obj.privateField;
        return is;
    }
};
```

---

## Extending the Project

### Task 1 Extensions

**Add parallel resistor calculation:**
```cpp
Resistor operator||(const Resistor& other) const {
    // Parallel: 1/R_total = 1/R1 + 1/R2
    double r_parallel = (resistance * other.resistance) / 
                        (resistance + other.resistance);
    return Resistor(r_parallel);
}

// Usage:
Resistor r1(6), r2(3);
Resistor r_parallel = r1 || r2;  // Result: 2 ohms
```

**Add compound assignment:**
```cpp
Resistor& operator+=(const Resistor& other) {
    resistance += other.resistance;
    return *this;
}

Resistor& operator*=(int multiplier) {
    resistance *= multiplier;
    return *this;
}
```

**Add comparison operators:**
```cpp
bool operator<(const Resistor& other) const {
    return resistance < other.resistance;
}

bool operator>(const Resistor& other) const {
    return resistance > other.resistance;
}
```

### Task 2 Extensions

**Add inequality operator:**
```cpp
bool operator!=(const Student& other) const {
    return !(*this == other);
}
```

**Add comparison by semester:**
```cpp
bool operator<(const Student& other) const {
    return semester < other.semester;
}
```

**Add stream input:**
```cpp
friend std::istream& operator>>(std::istream& is, Student& s) {
    is >> s.name >> s.surname >> s.studentNumber >> s.semester;
    return is;
}
```

**Add addition (combine study periods):**
```cpp
Student operator+(const Student& other) const {
    if (*this == other) {
        return Student(name, surname, studentNumber, 
                      semester + other.semester);
    }
    return *this;
}
```

---

## Learning Outcomes

After studying this code, you will understand:

1. **Operator Overloading Fundamentals**
   - When to use member vs friend functions
   - Return types for different operators
   - Const correctness in operators

2. **Increment/Decrement Operators**
   - Pre-increment vs post-increment
   - Dummy int parameter for post-increment
   - Reference vs value return

3. **Arithmetic Operators**
   - Creating new objects
   - Compound assignment pattern
   - Symmetry considerations

4. **Comparison Operators**
   - Defining equality semantics
   - Implementing other comparisons from basic ones
   - Boolean operators for state checking

5. **Stream Operators**
   - Friend functions for stream insertion
   - Chaining mechanism
   - Formatting output

6. **Design Decisions**
   - What fields determine equality
   - When to use operators vs named methods
   - Balancing convenience vs clarity

---

## Additional Resources

### Documentation
- [C++ Operator Overloading](https://en.cppreference.com/w/cpp/language/operators)
- [Stream Operators](https://en.cppreference.com/w/cpp/io/basic_ostream/operator_ltlt)
- [Increment/Decrement](https://en.cppreference.com/w/cpp/language/operator_incdec)

### Recommended Reading
- "Effective C++" by Scott Meyers - Items on operator overloading
- "C++ Primer" by Stanley Lippman - Chapter on Overloaded Operations
- "The C++ Programming Language" by Bjarne Stroustrup

---

## License

Educational material for learning C++ operator overloading and class design.

## Notes

- Comment format: `// task X - description`
- All code uses C++17 standard
- Designed for clarity and educational value
- Demonstrates industry-standard patterns

---

**Focus Areas**: Operator overloading, friend functions, pre/post increment distinction, const correctness, stream operators, arithmetic operators.
