# Python Exercises — Block 6 / Class 7 (T1–T7 & Homework5)

> **Language:** Python 3.10+  
> **Author:** Senior Software Engineer  
> **All programs are written and documented in English.**

---

## Table of Contents

| File | Task | Topic |
|------|------|-------|
| [t1.py](#t1) | T1 | `QuadraticFunction` class — roots with edge cases |
| [t2.py](#t2) | T2 | `Fraction` class — reduce, add, subtract, multiply, divide |
| [t3.py](#t3) | T3 | `ComplexNumber` class — modulus, static add & multiply |
| [t4.py](#t4) | T4 | `ComplexNumber` extended — full operator overloading |
| [t5.py](#t5) | T5 | Linked list of ints — append max, remove by index |
| [t6.py](#t6) | T6 | Linked list of `Person` — conditional removal, append author |
| [t7.py](#t7) | T7 | Linked list of `(char, number)` — insert second-to-last |
| [homework5.py](#homework5) | Homework5 | Linked list of strings — remove every 2nd lowercase, move long elem |

---

## T1

**File:** `t1.py`

### Description
Class `QuadraticFunction` stores `ax² + bx + c`. The `solve()` method returns all roots with a `SolutionType` enum covering:

| Case | Result |
|------|--------|
| `a=0, b=0, c=0` | Infinite solutions |
| `a=0, b=0, c≠0` | No solution |
| `a=0, b≠0` | Linear: one root `x = -c/b` |
| `Δ > 0` | Two distinct real roots |
| `Δ = 0` | One repeated root |
| `Δ < 0` | Complex roots (no real solution) |

### How to run
```bash
python t1.py
```

---

## T2

**File:** `t2.py`

### Description
Class `Fraction` stores `numerator/denominator`. Sign is normalised (denominator always positive).

Methods:
- `reduce()` — returns fraction in lowest terms using `math.gcd`
- `Fraction.add(f1, f2)` — static
- `Fraction.subtract(f1, f2)` — static
- `Fraction.multiply(f1, f2)` — static
- `Fraction.divide(f1, f2)` — static, raises `ZeroDivisionError` if f2 == 0

### How to run
```bash
python t2.py
```

---

## T3

**File:** `t3.py`

### Description
Basic `ComplexNumber(re, im)` class. Methods:
- `modulus()` — `√(re² + im²)`
- `ComplexNumber.add(z1, z2)` — static
- `ComplexNumber.multiply(z1, z2)` — static

### How to run
```bash
python t3.py
```

---

## T4

**File:** `t4.py`

### Description
Full-featured `ComplexNumber` with Python operator overloading:

| Operator | Behaviour |
|----------|-----------|
| `==`, `!=` | Value comparison (also works with scalars) |
| `-z` | Negation |
| `z1 + z2`, `z + scalar`, `scalar + z` | Addition |
| `z1 - z2`, `z - scalar`, `scalar - z` | Subtraction |
| `z1 * z2`, `z * scalar`, `scalar * z` | Multiplication |
| `z1 / z2` | Division — returns `None` if divisor is zero |
| `z / scalar`, `scalar / z` | Mixed division |
| `abs(z)` | Modulus via `__abs__` |
| `z.argument()` | `atan2(im, re)` in radians |
| `z.exponential_form()` | `r·exp(j·θ)` string |

### How to run
```bash
python t4.py
```

---

## T5

**File:** `t5.py`

### Description
`SinglyLinkedList` of integers. Function `append_max_and_remove(lst, remove_index)`:
1. Finds the maximum value and appends it to the tail.
2. Removes the element at `remove_index` (0-based).
3. Returns `True` if removal succeeded, `False` if index was out of range.

### How to run
```bash
python t5.py
```

### Example
```
Original : 5 → 3 → 9 → 1 → 7 → None
After    : 5 → 3 → 1 → 7 → 9 → None   (max=9 appended, index 2 removed)
Removed  : True
```

---

## T6

**File:** `t6.py`

### Description
`PersonLinkedList` storing `Person(first_name, last_name)` records. Function `process_list(lst)`:
1. Checks all first names. If any appears **3 or more times**, removes the **2nd element** of the list.
2. Appends the exam author (`Jan Kowalski`) at the end.
3. Returns the appended node.

### How to run
```bash
python t6.py
```

---

## T7

**File:** `t7.py`

### Description
`PairLinkedList` storing `CharNumPair(char, number)` records. Function `insert_second_to_last(pair)`:
- Inserts the new pair as the **second-to-last element**.
- Handles edge cases: empty list and single-element list.
- Returns the inserted `PairNode`.

### How to run
```bash
python t7.py
```

### Example
```
Before : ('a',1) → ('b',2) → ('c',3) → ('d',4) → None
After  : ('a',1) → ('b',2) → ('c',3) → ('X',99) → ('d',4) → None
```

---

## Homework5

**File:** `homework5.py`

### Description
`StringLinkedList` filled by the user. Two functions:

**Function 1 — `remove_every_second_lowercase(lst)`**
- Iterates through the list counting elements whose first character is a lowercase letter.
- Removes every **2nd** such element (i.e., 2nd, 4th, 6th … lowercase-starting elements).
- Returns the count of removed elements.

**Function 2 — `move_first_longer_to_front(lst)`**
- Finds the **first element** whose length is strictly greater than the lengths of **both** its two predecessors.
- Moves it to the front of the list.
- Returns `True` if moved, `False` if no such element exists.

### How to run
```bash
python homework5.py
```

---

## Requirements

```
Python 3.10+
Standard library only: math, dataclasses, __future__
```

---

## Project Structure

```
.
├── t1.py           # T1  — QuadraticFunction class
├── t2.py           # T2  — Fraction class
├── t3.py           # T3  — ComplexNumber (basic)
├── t4.py           # T4  — ComplexNumber (full operator overloading)
├── t5.py           # T5  — Linked list: append max, remove by index
├── t6.py           # T6  — Linked list of Person: conditional removal + append
├── t7.py           # T7  — Linked list of pairs: insert second-to-last
├── homework5.py    # Homework5 — Linked list of strings: remove/move operations
└── README.md       # This file
```
