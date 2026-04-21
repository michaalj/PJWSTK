# Python Exercises — Set 5 / Class 6 (T1–T8 & Homework4)

> **Language:** Python 3.10+  
> **Author:** Senior Software Engineer  
> **All programs are written and documented in English.**

---

## Table of Contents

| File | Task | Topic |
|------|------|-------|
| [t1.py](#t1) | T1 | Four arithmetic functions |
| [t2.py](#t2) | T2 | Kelvin → Celsius converter |
| [t3.py](#t3) | T3 | Factorial: iterative & recursive |
| [t4.py](#t4) | T4 | Min/Max index & value from any sequence |
| [t5.py](#t5) | T5 | Matrix functions: col-max vector, swap cols, replace row-max |
| [t6.py](#t6) | T6 | Scalar & matrix expression printer |
| [t7.py](#t7) | T7 | Line segment filter by length excess |
| [t8.py](#t8) | T8 | Car matrix: price ops, brand filter, diagonal discount |
| [homework4.py](#homework4) | Homework4 | Car matrix: while-loop price increase, filter, diagonal bonus |

---

## T1

**File:** `t1.py`

### Description
Defines four functions — `add`, `subtract`, `multiply`, `divide` — then reads `a` and `b` from the keyboard (enforcing `b ≠ 0`) and prints all results.

### Key concepts
- Function definitions with type hints
- Input validation loop for non-zero `b`
- `divide()` returns `None` and prints a warning on zero divisor

### How to run
```bash
python t1.py
```

---

## T2

**File:** `t2.py`

### Description
Function `kelvin_to_celsius(tk)` converts Kelvin to Celsius using `TC = TK - 272.15`. Returns `None` for negative inputs. Includes a demo conversion table.

### Key concepts
- Return type `float | None`
- Guard clause for physically invalid input
- f-string formatting with `:.2f`

### How to run
```bash
python t2.py
```

### Example output
```
  300 K  =  27.85 °C
  -10 K  →  None (invalid)
```

---

## T3

**File:** `t3.py`

### Description
Two implementations of factorial:
- `factorial_iterative(n)` — `for` loop
- `factorial_recursive(n)` — recursive call

Both verified against `math.factorial()` with a full comparison table for n = 0..15.

### Key concepts
- Iterative vs recursive design
- `math.factorial` as ground truth
- Error handling for negative input

### How to run
```bash
python t3.py
```

---

## T4

**File:** `t4.py`

### Description
Function `min_max_info(seq)` accepts any sequence and returns `(min_index, min_value, max_index, max_value)` without using `min()`/`max()` built-ins internally. Tested on a randomly generated list and on a tuple.

### Key concepts
- Generic `Sequence[Any]` type hint
- Manual single-pass scan for both min and max
- Comparison against `min()` / `max()` built-ins

### How to run
```bash
python t4.py
```

---

## T5

**File:** `t5.py`

### Description
Creates two matrices `A[W][K]` and `B[W][K]` with random values. Provides three reusable functions:

1. `max_column_vector(M, w, k)` — returns list of column maxima
2. `swap_columns(M, col1, col2)` — swaps two columns in-place
3. `replace_row_max(M, replacement)` — replaces max in each row with a given value

Both matrices are processed and printed before and after each operation.

### How to run
```bash
python t5.py
```

---

## T6

**File:** `t6.py`

### Description
Reads scalars `a`, `b`, `c` and an `n×n` matrix from the keyboard. Prints scalar expressions (`a+b`, `a+b+c`, `a*b`, `a*b+c`, `a*b*c`) and their element-wise matrix extensions.

### Key concepts
- Lambda functions for expression evaluation
- Nested loop for element-wise computation
- Clean tabular output with f-string formatting

### How to run
```bash
python t6.py
```

---

## T7

**File:** `t7.py`

### Description
Generates `n` random line segments stored in arrays `A` and `B`. Uses functions to:
- Compute segment length (`math.sqrt`)
- Compute average length
- Filter segments exceeding the average by a threshold (2 for A, 5 for B)

### Key concepts
- Named type aliases: `Point`, `Segment`
- `segment_length()` using Euclidean distance
- `filter_by_excess()` returns index, segment, and length

### How to run
```bash
python t7.py
```

---

## T8

**File:** `t8.py`

### Description
Two `n×n` matrices of `Car` dataclasses (`brand`, `year`, `price`). Three operations applied to both matrices via functions:

**a)** For each column: if a random car's price < last car's price in that column, add the youngest left-of-both-diagonals car's price to all non-last cars.

**b)** Print cars with brand not containing `'a'` or `'d'` AND price > oldest border car's price.

**c)** Reduce the 2 most expensive diagonal cars' prices by **20%**.

### Key concepts
- `@dataclass` for structured car records
- `deepcopy()` for independent matrix copies
- Diagonal/border position helpers
- `random.choice()` from a brand list

### How to run
```bash
python t8.py
```

---

## Homework4

**File:** `homework4.py`

### Description
Two `n×n` car matrices with three enhanced operations:

**a)** For each column: **while** last price > first price, add youngest non-border car's price to all non-last elements.

**b)** Print cars: brand has neither `'f'` nor `'z'` AND price < oldest car above both diagonals.

**c)** Increase the 2 cheapest diagonal cars' prices by **15%**.

Both matrices are processed independently using the same reusable functions.

### Key concepts
- `while` loop with convergence guard (`max_iter`)
- `is_above_both_diagonals(i, j, n)` helper
- Case-insensitive brand check with `.lower()`
- `deepcopy()` to ensure matrices are independent

### How to run
```bash
python homework4.py
```

---

## Requirements

```
Python 3.10+
Standard library only: random, math, dataclasses, copy
```

---

## Project Structure

```
.
├── t1.py           # T1  — Arithmetic functions
├── t2.py           # T2  — Kelvin → Celsius
├── t3.py           # T3  — Factorial iterative & recursive
├── t4.py           # T4  — Min/Max from any sequence
├── t5.py           # T5  — Matrix: col-max vector, swap cols, replace row-max
├── t6.py           # T6  — Scalar & matrix expression printer
├── t7.py           # T7  — Line segment filter
├── t8.py           # T8  — Car matrix: price ops & diagonal discount
├── homework4.py    # Homework4 — Car matrix: while-loop increase & diagonal bonus
└── README.md       # This file
```
