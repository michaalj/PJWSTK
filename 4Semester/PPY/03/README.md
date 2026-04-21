# Python Exercises — Set 3 (T1–T10 & Homework3)

> **Language:** Python 3.10+  
> **Author:** Senior Software Engineer  
> **All programs are written and documented in English.**

---

## Table of Contents

| File | Task | Topic |
|------|------|-------|
| [t1.py](#t1) | T1 | List: random numbers, sum, swap max↔min |
| [t2.py](#t2) | T2 | Pythagorean triples via list comprehension |
| [t3.py](#t3) | T3 | Nested tuple N×N, diagonal sum |
| [t4.py](#t4) | T4 | Matrix multiplication C = A × B |
| [t5.py](#t5) | T5 | Fill table, zero border > mean of positives |
| [t6.py](#t6) | T6 | Identity matrix, diagonal sum |
| [t7.py](#t7) | T7 | Anti-diagonal random, mean of off-diagonal |
| [t8.py](#t8) | T8 | Sequence 5n/(n+1), diagonal sum, reverse |
| [t9.py](#t9) | T9 | Border fill, zero condition, cyclic rotation |
| [t10.py](#t10) | T10 | Character frequency counter |
| [homework3.py](#homework3) | Homework3 | Advanced matrix fill + cyclic column shift |

---

## T1

**File:** `t1.py`

### Description
Creates a list of **20 pseudorandom integers** from `<-10, 20>`, computes their **sum**, then **swaps** the position of the largest and smallest elements.

### Key concepts
- List comprehension with `random.randint`
- `min()`, `max()`, `list.index()` for position finding
- Simultaneous swap via tuple unpacking

### How to run
```bash
python t1.py
```

### Example output
```
Original list: [12, -3, 7, 20, ...]
Sum of all elements: 83
Swapped: max (20 at index 3) <-> min (-10 at index 1)
List after swap: [12, 20, 7, -10, ...]
```

---

## T2

**File:** `t2.py`

### Description
Finds all **Pythagorean triples** `(a, b, c)` where `a, b, c ∈ [1, 30]` using a **list comprehension**. Results are stored as **tuples**.

### Key concepts
- Triple nested list comprehension
- Constraint `a ≤ b ≤ c` to avoid duplicates
- `a² + b² == c²` check

### How to run
```bash
python t2.py
```

### Example output
```
(3, 4, 5)   →  3² + 4² = 5²  (9 + 16 = 25)
(5, 12, 13) →  5² + 12² = 13²
...
Total: 5 triple(s) found.
```

---

## T3

**File:** `t3.py`

### Description
Creates an **N×N nested tuple** (N=10) filled with consecutive integers. Computes the **sum of the main diagonal** elements.

### Key concepts
- Generator expressions for immutable nested tuples
- Diagonal sum: `sum(matrix[i][i] for i in range(N))`

### How to run
```bash
python t3.py
```

---

## T4

**File:** `t4.py`

### Description
Creates two N×N matrices:
- **A**: random integers from `<-5, 14>`
- **B**: random integers from `<1, 10>`

Computes their **matrix product C = A × B** using standard O(n³) algorithm.

### Key concepts
- 2D list comprehension for matrix initialization
- Triple nested loop for matrix multiplication

### How to run
```bash
python t4.py
```

---

## T5

**File:** `t5.py`

### Description
Fills table `A[10][N]` with random integers from `<-15, 15>`. Then zeros out all **border elements** that are greater than the **arithmetic mean of all positive values** in the entire table.

### Key concepts
- `is_border(i, j)` helper function
- Mean computed only from positive values
- In-place modification

### How to run
```bash
python t5.py
```

---

## T6

**File:** `t6.py`

### Description
Creates an **N×N identity matrix** as a 2D list (1 on the main diagonal, 0 elsewhere). Computes the **diagonal sum** (which equals N).

### Key concepts
- List comprehension with conditional: `1 if i == j else 0`
- Diagonal sum verification

### How to run
```bash
python t6.py
```

---

## T7

**File:** `t7.py`

### Description
Creates an N×N 2D list where:
- **Anti-diagonal** positions: random integers from `<-10, 10>`
- **All other positions**: random integers from `<0, 20>`

Computes the **mean of elements not on either diagonal**.

### Key concepts
- `is_on_any_diagonal(i, j, n)`: checks both main and anti-diagonal
- Conditional list comprehension for off-diagonal collection

### How to run
```bash
python t7.py
```

---

## T8

**File:** `t8.py`

### Description
Fills N×N matrix X with the sequence **5n/(n+1)** for n = 1, 2, 3, ... (row-major order).

Then:
- Computes the **sum of both diagonal elements** (without double-counting the centre)
- **Reverses the order** of elements on both diagonals independently

### Key concepts
- `dict.fromkeys()` to deduplicate diagonal index union
- In-place list reversal with `list.reverse()`

### How to run
```bash
python t8.py
```

---

## T9

**File:** `t9.py`

### Description
Fills N×N matrix A:
- **Border**: random integers from `<0, 10>`
- **Interior**: random integers from `<-5, 5>`

**Step a)** Zeros out border elements greater than the largest value strictly above the main diagonal.

**Step b)** Cyclically rotates border elements **clockwise by X positions** (X entered by user).

### Key concepts
- `get_border_indices(n)`: collects border cells in clockwise order
- `max()` of above-diagonal elements
- Cyclic rotation using list slicing

### How to run
```bash
python t9.py
```

---

## T10

**File:** `t10.py`

### Description
Counts how many times **each character** appears in a user-supplied string. Prints results **sorted ascending by count** (alphabetically as tiebreaker).

### Key concepts
- Manual frequency dict using `dict.get()`
- `sorted()` with compound `lambda` key
- Visual bar chart using `█` characters

### How to run
```bash
python t10.py
```

### Example session
```
Enter a sequence of characters: hello world

Character frequencies (sorted ascending by count):
    Char   Count  Bar
  ----------------------------------------
       e       1  █
       h       1  █
       d       1  █
       r       1  █
       w       1  █
       ' '     2  ██
       o       2  ██
       l       3  ███
```

---

## Homework3

**File:** `homework3.py`

### Description
Advanced matrix task with three parts:

**a) Matrix fill:**
- Elements **above BOTH diagonals**: random float from `<-3i-1, 5j+4>` (i, j = indices)
- All other elements: random float from `<0, X>` where user provides X with `1 < X < 7`

**b) Column shift:**
- If column sum **> threshold T** (user-supplied): shift column **UP cyclically by 2**
- Otherwise: shift column **DOWN cyclically by K** (K is a constant)

**c)** Prints matrix **before and after** the shift.

### Key concepts
- `is_above_both_diagonals(i, j, n)`: both diagonal conditions combined
- `random.uniform()` for float ranges (with low/high swap safety)
- `cyclic_shift_column()`: generic up/down column rotator using list slicing

### How to run
```bash
python homework3.py
```

### Example session
```
Enter X (must satisfy 1 < X < 7): 4.5
Enter threshold T (column sum compared to T): 10.0

Matrix A BEFORE shift:
  ...

Column sums: [8.3, 14.2, 3.1, 11.5, 6.0]
Threshold T = 10.0
  Column 0: sum=8.3  ≤ T  → shifted DOWN by 1 (K)
  Column 1: sum=14.2 > T  → shifted UP by 2
  ...

Matrix A AFTER shift:
  ...
```

---

## Requirements

```
Python 3.10+
No external libraries — only built-in module: random
```

---

## Project Structure

```
.
├── t1.py           # T1  — List: random, sum, swap
├── t2.py           # T2  — Pythagorean triples (list comprehension)
├── t3.py           # T3  — Nested tuple, diagonal sum
├── t4.py           # T4  — Matrix multiplication C = A * B
├── t5.py           # T5  — Table fill, zero border > mean
├── t6.py           # T6  — Identity matrix
├── t7.py           # T7  — Anti-diagonal random, off-diagonal mean
├── t8.py           # T8  — Sequence fill, diagonal sum, reverse
├── t9.py           # T9  — Border fill, zero condition, cyclic rotation
├── t10.py          # T10 — Character frequency counter
├── homework3.py    # Homework3 — Advanced matrix fill + cyclic column shift
└── README.md       # This file
```
