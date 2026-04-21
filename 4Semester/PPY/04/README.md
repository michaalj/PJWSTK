# Python Exercises — Set 4 (T1–T9)

> **Language:** Python 3.10+  
> **Author:** Senior Software Engineer  
> **All programs are written and documented in English.**

---

## Table of Contents

| File | Task | Topic |
|------|------|-------|
| [t1.py](#t1) | T1 | List filtering — divisible by 7 not 5 |
| [t2.py](#t2) | T2 | Binary conversion via remainder algorithm |
| [t3.py](#t3) | T3 | DNA triplet search (exists / not exists) |
| [t4.py](#t4) | T4 | DNA triplet search with positions |
| [t5.py](#t5) | T5 | Prime factorization with step-by-step output |
| [t6.py](#t6) | T6 | Social platform tag frequency analysis |
| [t7.py](#t7) | T7 | Products bought together (market basket) |
| [t8.py](#t8) | T8 | Blood type distribution analysis |
| [t9.py](#t9) | T9 | Hospital patient data analysis |

---

## T1

**File:** `t1.py`

### Description
Generates a list of **1000 random natural numbers** from `[1, 100]`. Creates a second list containing only numbers **divisible by 7 but NOT divisible by 5**. Prints the filtered list.

### Key concepts
- List comprehension with `random.randint`
- Combined filter: `n % 7 == 0 and n % 5 != 0`

### How to run
```bash
python t1.py
```

### Example output
```
Numbers divisible by 7 but NOT by 5: [7, 14, 21, 28, ...]
Count: 82 out of 1000
```

---

## T2

**File:** `t2.py`

### Description
Converts a natural number **N** to its **binary representation** using the manual remainder algorithm described in the task:
1. Compute `N % 2` → collect remainder
2. Set `N = N // 2`
3. Repeat until `N == 0`
4. Reverse the collected remainders → binary digits

Each division step is printed for transparency. The result is verified against Python's built-in `bin()`.

### Key concepts
- `while` loop with `//` and `%`
- List of remainders reversed with `[::-1]`
- `"".join()` to build the final string

### How to run
```bash
python t2.py
```

### Example session
```
Enter a natural number N (>= 0): 10

Conversion steps for N = 10:
  10 // 2 = 5   remainder 0
  5  // 2 = 2   remainder 1
  2  // 2 = 1   remainder 0
  1  // 2 = 0   remainder 1

Remainders reversed: 1010
Result: 10 in binary = 1010
```

---

## T3

**File:** `t3.py`

### Description
Checks whether specific **three-base (triplet) segments** (e.g. `AAA`, `ATT`, `GGG`, `AGG`) exist anywhere in a long DNA sequence using Python's `in` operator.

### Key concepts
- `str.in` operator for substring existence check
- Predefined sequence and triplet list

### How to run
```bash
python t3.py
```

### Example output
```
AAA  →  FOUND
ATT  →  FOUND
GGG  →  NOT FOUND
AGG  →  FOUND
```

---

## T4

**File:** `t4.py`

### Description
Extension of T3: finds **all positions** where each triplet occurs in the sequence (including overlapping matches). Highlights the matched fragment in context.

### Key concepts
- `str.find(sub, start)` in a `while` loop for overlapping search
- `start = idx + 1` to allow overlapping hits
- Inline highlighting with string slicing

### How to run
```bash
python t4.py
```

### Example output
```
  AAA  →  FOUND at position(s): 0, 1, 2, 22, 23, 24, 25
           position  0: [AAA]AAGGAATTCCCC...
           position  1: A[AAA]AGGAATTCCCC...
           ...
```

---

## T5

**File:** `t5.py`

### Description
Computes the **prime factorization** of N, printing every division step as shown in the task example:

```
N = 180  →  180 = 2^2 * 3^2 * 5^1
```

Algorithm:
- Start with `k = 2`
- If `N % k == 0`, count the multiplicity while dividing out `k`
- Increment `k` and repeat until `N == 1`

### Key concepts
- Nested `while` loops for factor extraction
- `dict` to store `{prime: exponent}` pairs
- Step-by-step console trace

### How to run
```bash
python t5.py
```

---

## T6

**File:** `t6.py`

### Description
Analyses tag frequency across a list of social media posts (each post = a list of tags). Identifies **all unique tags** using a `set`, counts occurrences using a `dict`, and displays a ranked frequency table.

### Key concepts
- `set` comprehension: `{tag for post in posts for tag in post}`
- Dict-based counter
- `sorted()` with compound `lambda` key `(-count, name)`
- Visual bar chart with `█`

### How to run
```bash
python t6.py
```

### Example output
```
Tag frequency (most popular first):
  python                     8  ████████
  programming                4  ████
  algorithms                 4  ████
  ...
```

---

## T7

**File:** `t7.py`

### Description
Finds all **pairs of products** bought together across a list of transactions, then reports which pairs appear most frequently (market basket analysis).

### Key concepts
- `set(transaction)` for unique products per transaction
- `itertools.combinations(sorted(...), 2)` for all pairs
- Dict for pair counting
- Filter for pairs with 2+ co-occurrences

### How to run
```bash
python t7.py
```

### Example output
```
Products bought together (2 or more times):
  ('bread', 'milk')              4 occurrences
  ('bread', 'eggs')              2 occurrences
  ('milk', 'eggs')               2 occurrences
  ...
```

---

## T8

**File:** `t8.py`

### Description
Counts the number of patients for each **ABO + Rh blood type** and the total count of **Rh+** vs **Rh-** patients. All 8 standard blood types are initialised so absent types show `0`.

### Key concepts
- `set` of all possible blood types
- Dict initialised from the full set
- `str.endswith("+"/"-")` for Rh factor detection

### How to run
```bash
python t8.py
```

### Example output
```
Blood type distribution:
  0+     :   2 patient(s)  ██
  A+     :   2 patient(s)  ██
  A-     :   1 patient(s)  █
  ...
Rh+  : 6 patient(s)
Rh-  : 3 patient(s)
```

---

## T9

**File:** `t9.py`

### Description
Analyses a nested **hospital patient dict** (keyed by date) to produce three reports:

1. **Most frequent diagnoses** (sorted descending by occurrence)
2. **Most frequently prescribed medications** (sorted descending)
3. **Days with the most distinct medications prescribed** (using `set` per day)

### Key concepts
- Dict iteration with `.values()` and `.items()`
- `set()` to find unique medications per day
- `max()` with `.values()` for peak days
- Compound sorting with `(-count, name)` key

### How to run
```bash
python t9.py
```

### Example output
```
Most frequent diagnoses:
  - pneumonia                    4 occurrences
  - flu                          2 occurrences
  - ...

Most frequently prescribed medications:
  - antibiotic                   3 prescriptions
  - antipyretic drugs            2 prescriptions
  - ...

Days with the most distinct medications prescribed (2 unique medication(s)):
  - 2024-03-01: 2 unique medication(s) → ['antibiotic', 'antipyretic drugs']
  - 2024-03-03: 2 unique medication(s) → ['flu medication', 'throat lozenges']
  - 2024-03-04: 2 unique medication(s) → ['antibiotic', 'antipyretic drugs']
```

---

## Requirements

```
Python 3.10+
Standard library only: random, itertools
```

---

## Project Structure

```
.
├── t1.py       # T1  — List filter: divisible by 7 not 5
├── t2.py       # T2  — Binary conversion (remainder algorithm)
├── t3.py       # T3  — DNA triplet existence check
├── t4.py       # T4  — DNA triplet search with positions
├── t5.py       # T5  — Prime factorization
├── t6.py       # T6  — Social tag frequency analysis
├── t7.py       # T7  — Market basket: products bought together
├── t8.py       # T8  — Blood type distribution
├── t9.py       # T9  — Hospital patient data analysis
└── README.md   # This file
```
