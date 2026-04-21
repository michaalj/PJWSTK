# Python Exercises — T1 through T7 & Homework1

> **Language:** Python 3.10+  
> **Author:** Senior Software Engineer  
> **All programs are written and documented in English.**

---

## Table of Contents

| File | Task | Topic |
|------|------|-------|
| [t1.py](#t1) | T1 | Printing messages |
| [t2.py](#t2) | T2 | User input & age calculation |
| [t3.py](#t3) | T3 | Integer (floor) division |
| [t4.py](#t4) | T4 | Modulo (remainder) |
| [t5.py](#t5) | T5 | Rectangle area (float input) |
| [t6.py](#t6) | T6 | Constant pi with formatting |
| [t7.py](#t7) | T7 | Arithmetic & math operations |
| [homework1.py](#homework1) | Homework1 | Coordinate system conversion |

---

## T1

**File:** `t1.py`

### Description
Prints two arbitrary messages to the screen using the built-in `print()` function.

### Key concepts
- `print()` — standard output

### How to run
```bash
python t1.py
```

### Expected output
```
Hello, World!
Welcome to Python programming!
```

---

## T2

**File:** `t2.py`

### Description
Asks the user for their **name** and **birth year**, then calculates and displays their age based on the current year (2026).

### Key concepts
- `input()` — reading user input
- `int()` — type casting string to integer
- f-strings — formatted string output

### How to run
```bash
python t2.py
```

### Example session
```
Enter your name: Alice
Enter your birth year: 1995
Hello, Alice! You are 31 years old.
```

---

## T3

**File:** `t3.py`

### Description
Calculates the **floor division** (integer division without remainder) of two predefined integers: `a = 37` and `b = 11`.

### Key concepts
- `//` — floor division operator

### How to run
```bash
python t3.py
```

### Expected output
```
Integer division of 37 by 11 = 3
```

### Math
```
37 // 11 = 3   (because 11 × 3 = 33, and 37 - 33 = 4)
```

---

## T4

**File:** `t4.py`

### Description
Calculates the **remainder** of integer division for `a = 37` and `b = 11`.

### Key concepts
- `%` — modulo operator

### How to run
```bash
python t4.py
```

### Expected output
```
Remainder of 37 divided by 11 = 4
```

### Math
```
37 % 11 = 4   (because 37 = 11 × 3 + 4)
```

---

## T5

**File:** `t5.py`

### Description
Reads two **float** values (`a` and `b`) from the keyboard and calculates the **area of a rectangle**.

### Key concepts
- `float(input())` — reading float input from user
- Arithmetic multiplication
- f-string formatting with `:.2f` (2 decimal places)

### How to run
```bash
python t5.py
```

### Example session
```
Enter the length of side a: 5.5
Enter the length of side b: 3.2
The area of the rectangle is: 17.60
```

### Formula
```
area = a × b
```

---

## T6

**File:** `t6.py`

### Description
Displays the value of the mathematical constant **π (pi)** using Python's `math` module, formatted to **3 decimal places**.

### Key concepts
- `import math` — standard library
- `math.pi` — built-in constant
- f-string with `:.3f` precision formatting

### How to run
```bash
python t6.py
```

### Expected output
```
The value of pi = 3.142
```

---

## T7

**File:** `t7.py`

### Description
Asks the user for two numbers `a` and `b`, then computes and displays:

| Operation | Expression |
|-----------|------------|
| Sum | `a + b` |
| Difference | `a - b` |
| Product | `a × b` |
| Quotient | `a / b` |
| Square root | `√(a + b)` |
| Power | `a^b` |
| Power | `b^a` |

### Key concepts
- `math.sqrt()` — square root
- `**` — exponentiation operator
- Edge case handling: division by zero, negative value under square root

### How to run
```bash
python t7.py
```

### Example session
```
Enter number a: 4
Enter number b: 2

Results for a = 4.0 and b = 2.0:
  Sum          (a + b)   = 6.0
  Difference   (a - b)   = 2.0
  Product      (a * b)   = 8.0
  Quotient     (a / b)   = 2.0
  Square root  √(a + b)  = 2.449490
  Power        a^b       = 16.0
  Power        b^a       = 16.0
```

---

## Homework1

**File:** `homework1.py`

### Description
Asks the user for **Cartesian coordinates** `(x, y, z)` of a point in 3D space and converts them to:

- **Cylindrical coordinates** `(r, φ, z)`
- **Spherical coordinates** `(ρ, θ, φ)`

Results are displayed in both **radians** and **degrees** for angle values.

### Key concepts
- `import math` — `sqrt`, `atan2`, `degrees`
- Separation of logic into dedicated functions with type hints
- Input validation loop with `try/except`
- Clean, readable console output

### Conversion formulas

**Cartesian → Cylindrical:**
```
r   = √(x² + y²)
φ   = atan2(y, x)
z   = z             (unchanged)
```

**Cartesian → Spherical:**
```
ρ     = √(x² + y² + z²)
θ     = atan2(√(x² + y²), z)   — polar angle from Z axis
φ     = atan2(y, x)             — azimuthal angle
```

### How to run
```bash
python homework1.py
```

### Example session
```
==================================================
  Coordinate System Converter
  Cartesian -> Cylindrical & Spherical
==================================================
Enter Cartesian coordinates of a point in 3D space:

  x = 1
  y = 1
  z = 1

==================================================
  INPUT  — Cartesian coordinates
==================================================
  x = 1.0
  y = 1.0
  z = 1.0

==================================================
  OUTPUT — Cylindrical coordinates (r, φ, z)
==================================================
  r   = 1.414214
  φ   = 0.785398 rad  (45.0000°)
  z   = 1.000000

==================================================
  OUTPUT — Spherical coordinates (ρ, θ, φ)
==================================================
  ρ   = 1.732051
  θ   = 0.955317 rad  (54.7356°)
  φ   = 0.785398 rad  (45.0000°)
==================================================
```

### Edge cases handled
- If `ρ = 0` (origin point), `θ` is set to `0` to avoid division by zero.
- Non-numeric input triggers a re-prompt with a clear error message.

---

## Requirements

```
Python 3.10+
No external libraries required — only built-in math module is used.
```

---

## Project Structure

```
.
├── t1.py           # T1 — Print two messages
├── t2.py           # T2 — Name & age input
├── t3.py           # T3 — Floor division
├── t4.py           # T4 — Modulo
├── t5.py           # T5 — Rectangle area
├── t6.py           # T6 — Pi constant
├── t7.py           # T7 — Full arithmetic suite
├── homework1.py    # Homework1 — Coordinate converter
└── README.md       # This file
```
