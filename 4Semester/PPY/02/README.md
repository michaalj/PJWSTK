# Python Exercises — Set 2 (T1–T9 & Homework2)

> **Language:** Python 3.10+  
> **Author:** Senior Software Engineer  
> **All programs are written and documented in English.**

---

## Table of Contents

| File | Task | Topic |
|------|------|-------|
| [t1.py](#t1) | T1 | Pseudorandom number generation |
| [t2.py](#t2) | T2 | Min / Max of three numbers |
| [t3a.py](#t3a) | T3a | Pythagorean triple checker |
| [t3b.py](#t3b) | T3b | Quadratic equation solver |
| [t4.py](#t4) | T4 | while loop — y = 3x |
| [t5.py](#t5) | T5 | Multiplication table 1–100 |
| [t6.py](#t6) | T6 | Split-square number search |
| [t7.py](#t7) | T7 | Recurrence sequence |
| [t8.py](#t8) | T8 | sin(x) Taylor series |
| [t9.py](#t9) | T9 | Catalan numbers |
| [homework2.py](#homework2) | Homework2 | Piecewise function table |

---

## T1

**File:** `t1.py`

### Description
Generates **5 pseudorandom integers** from the range `[1, 100]` using Python's built-in `random` module.

### Key concepts
- `import random`
- `random.randint(a, b)` — inclusive on both ends

### How to run
```bash
python t1.py
```

### Example output
```
5 pseudorandom numbers from range [1, 100]:
  [1] 47
  [2] 83
  [3] 12
  [4] 65
  [5] 29
```

---

## T2

**File:** `t2.py`

### Description
Reads **three numbers** from the user and prints the **largest** and **smallest** values.

### Key concepts
- `max()` / `min()` — built-in aggregation functions
- `float(input())` — type-safe user input

### How to run
```bash
python t2.py
```

### Example session
```
Enter first number:  10
Enter second number: 3
Enter third number:  7

Largest  value: 10.0
Smallest value: 3.0
```

---

## T3a

**File:** `t3a.py`

### Description
Checks whether three positive numbers `a`, `b`, `c` form a **Pythagorean triple** (i.e., satisfy `a² + b² = c²`).  
The sides are sorted internally so the user can enter them in any order.

### Key concepts
- `sorted()` — ascending sort to identify the hypotenuse
- Dedicated function `is_pythagorean_triple()` with input validation loop

### How to run
```bash
python t3a.py
```

### Example session
```
Enter a: 3
Enter b: 4
Enter c: 5
✔  (3.0, 4.0, 5.0) IS a Pythagorean triple.
```

---

## T3b

**File:** `t3b.py`

### Description
Solves the quadratic equation **ax² + bx + c = 0** for real or complex roots.

### Key concepts
- Discriminant `Δ = b² - 4ac`
- `math.sqrt()` for real roots
- Three branches: two roots / one repeated root / complex roots
- Output formatted to **2 decimal places**

### How to run
```bash
python t3b.py
```

### Example session
```
Enter coefficient a: 1
Enter coefficient b: -5
Enter coefficient c: 6

  Equation: (1.00)x² + (-5.00)x + (6.00) = 0
  Discriminant Δ = 1.00
  Two distinct real roots:
    x1 = 3.00
    x2 = 2.00
```

---

## T4

**File:** `t4.py`

### Description
Uses a **`while` loop** to compute `y = 3x` for integer values of `x` from `0` to `10`.

### Key concepts
- `while` loop with manual counter increment
- Formatted tabular output

### How to run
```bash
python t4.py
```

### Expected output
```
   x    y = 3x
----------------
   0         0
   1         3
   2         6
   ...
  10        30
```

---

## T5

**File:** `t5.py`

### Description
Displays a **multiplication table** for numbers `1` to `100` using **nested `for` loops**.  
A header row is reprinted every 20 rows to keep the output navigable.

### Key concepts
- Nested `for` loops
- f-string alignment with `>` fill and fixed column width

### How to run
```bash
python t5.py
```

> **Note:** Output is 100 rows × 100 columns. Consider piping to a file:
> ```bash
> python t5.py > multiplication_table.txt
> ```

---

## T6

**File:** `t6.py`

### Description
Finds all **4-digit numbers** `N` in `[1000, 9999]` satisfying:

```
N = (first two digits)² + (last two digits)²
```

Example: `1233 = 12² + 33²`

The program also counts how many such numbers exist.

### Key concepts
- Integer digit splitting: `n // 100` and `n % 100`
- Brute-force search with formatted output

### How to run
```bash
python t6.py
```

### Expected output
```
Numbers in [1000, 9999] where N = (first_half)² + (second_half)²:

  1233  =  12² + 33²  =  144 + 1089
  ...

Total count: X
```

---

## T7

**File:** `t7.py`

### Description
Computes terms of the recurrence sequence until one exceeds the user-supplied value `k`:

```
a0 = 1
a1 = 2
an = 3 * a(n-1) + a(n-2)
```

### Key concepts
- Iterative recurrence (no recursion — avoids stack overflow)
- Early-exit checks for `a0` and `a1`

### How to run
```bash
python t7.py
```

### Example session
```
Enter value k: 100
Smallest term greater than 100: a4 = 235
```

---

## T8

**File:** `t8.py`

### Description
Computes successive approximations of **sin(x)** using the **Taylor/Maclaurin series**, stopping when the absolute value of the current term is below the given precision `eps`:

```
sin(x) = Σ (-1)^i * x^(2i+1) / (2i+1)!   for i = 0, 1, 2, ...
```

Results are printed in a table alongside the exact `math.sin(x)` value for comparison.

### Key concepts
- `math.factorial()` for term denominators
- `while` loop with convergence condition
- Comparison against standard library result

### How to run
```bash
python t8.py
```

### Example session
```
Enter x (in radians): 1.0
Enter precision eps (e.g. 0.0001): 0.0001
...
Final approximation: 0.8414709846
math.sin(1.0)      : 0.8414709848
```

---

## T9

**File:** `t9.py`

### Description
Generates all **Catalan numbers** less than **1 000 000** using the recurrence:

```
C0       = 1
C(n+1)   = (4n + 2) / (n + 2) * Cn
```

Reports the total count, and how many are **even** vs **odd**.

### Key concepts
- Integer recurrence with `//` to avoid floating-point drift
- `% 2` parity check

### How to run
```bash
python t9.py
```

### Expected output (partial)
```
  C0   =          1  (odd)
  C1   =          1  (odd)
  C2   =          2  (even)
  C3   =          5  (odd)
  C4   =         14  (even)
  ...

Total count : 13
Even numbers: X
Odd numbers : X
```

---

## Homework2

**File:** `homework2.py`

### Description
For `x ∈ {0.1, 0.2, ..., 1.0}` and `k` user-supplied `y` values, computes and prints a table of the **piecewise function**:

```
f(x, y) = Σ(i=1..10) (x+y)^i / i!    if sin(x) > cos(y)
         = x⁵ + x³y² + y⁴             otherwise
```

Output includes both a compact aligned table and a detailed verbose listing showing which branch was taken.

### Key concepts
- Piecewise function with conditional branching
- `math.sin()`, `math.cos()`, `math.factorial()`
- Nested loops over x and y
- Formatted table output

### How to run
```bash
python homework2.py
```

### Example session
```
How many y values do you want to enter (k)? 2
  Enter y[1]: 0.5
  Enter y[2]: 1.0

             x       y=0.5       y=1.0
==========================================
           0.1      0.1603      0.3490
           0.2      ...
           ...
```

---

## Requirements

```
Python 3.10+
No external libraries — only built-in modules: random, math
```

---

## Project Structure

```
.
├── t1.py           # T1  — Pseudorandom numbers
├── t2.py           # T2  — Min / Max of three inputs
├── t3a.py          # T3a — Pythagorean triple checker
├── t3b.py          # T3b — Quadratic equation solver
├── t4.py           # T4  — while loop: y = 3x
├── t5.py           # T5  — Multiplication table 1–100
├── t6.py           # T6  — Split-square number search
├── t7.py           # T7  — Recurrence sequence
├── t8.py           # T8  — sin(x) Taylor series
├── t9.py           # T9  — Catalan numbers
├── homework2.py    # Homework2 — Piecewise function table
└── README.md       # This file
```
