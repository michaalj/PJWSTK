# Python Exercises — Block 9 / Class 9 (T1–T4 & Homework6)

> **Language:** Python 3.10+  
> **Author:** Senior Software Engineer  
> **All programs are written and documented in English.**

---

## Table of Contents

| File | Task | Topic |
|------|------|-------|
| [t1.py](#t1) | T1 | NumPy — piecewise function, transpose, border rotation |
| [t2.py](#t2) | T2 | NumPy — range-based fill, cyclic column shift by sum |
| [t3.py](#t3) | T3 | NumPy — border fill, cyclic column shift by first/last |
| [t4_pogoda.py](#t4-pogoda) | T4a | Pandas — weather data preprocessing for ML |
| [t4_loty.py](#t4-loty) | T4b | Pandas — airline satisfaction preprocessing for ML |
| [homework6.py](#homework6) | Homework6 | Sklearn — 4-classifier comparison on loty.csv |

---

## T1

**File:** `t1.py`

### Description
NumPy-based n×n matrix operations:

1. Fill matrix **A** with random integers from `<a, b>` (user-supplied).
2. For elements **left of both diagonals** apply piecewise function `f(x)`:
   - `f(x) = x² - 3x` if `x > -4`
   - `f(x) = 1 / (sin(x) + 4)` otherwise
3. Transpose A → **B**.
4. Rotate border elements of A **counter-clockwise by 4** positions.
5. Print all matrices.

### Key concepts
- `np.random.randint`
- Custom mask: `is_left_of_both_diagonals_mask(n)`
- Manual counter-clockwise border index traversal
- `np.roll` not used — explicit index reordering

### How to run
```bash
python t1.py
```

---

## T2

**File:** `t2.py`

### Description
NumPy-based n×n matrix fill and column shifting:

**Fill:**
- Elements **above both diagonals**: `np.random.uniform(-3i-1, 5j+4)`
- All other elements: `np.random.uniform(0, X)` where `1 < X < 7` (validated)

**Column shift (per column):**
- Column sum > threshold T → shift column **UP by 2** (`np.roll(col, -2)`)
- Otherwise → shift column **DOWN by K** (`np.roll(col, K)`, K constant)

### How to run
```bash
python t2.py
```

---

## T3

**File:** `t3.py`

### Description
NumPy-based n×n matrix with border-specific filling and conditional column shifts:

**Fill:**
- **Border** elements: `np.random.uniform(2i-4, 4j+5)`
- Interior elements: `np.random.uniform(0, X)` where `2 < X < 8`

**Column shift:**
- `first_element < last_element` → shift **UP by 1**
- Otherwise → shift **DOWN by K**

### How to run
```bash
python t3.py
```

---

## T4 — pogoda.csv

**File:** `t4_pogoda.py`

### Description
Full ML preprocessing pipeline for the **Australian weather dataset**:

| Step | Action |
|------|--------|
| 1 | Load CSV, display sample and dtypes |
| 2 | Print row count before cleaning |
| 3 | Drop columns with >40% missing values + `Date`, `Location` |
| 4 | Drop rows containing any `NaN` |
| 5 | Print row count after cleaning |
| 6 | Print first 30 rows |
| 7 | `LabelEncoder` on all string columns; print encoding maps |
| 8 | Print first 30 rows after encoding |
| 9 | Stratified split: **60% train / 20% valid / 20% test** |
| 10 | `StandardScaler` on all splits; SMOTE if class imbalance detected |

### Target column
`RainTomorrow` (binary: 0 = No, 1 = Yes)

### How to run
```bash
# Place pogoda.csv in the same directory
python t4_pogoda.py
```

### Dependencies
```
pip install pandas scikit-learn
pip install imbalanced-learn   # optional — for SMOTE
```

---

## T4 — loty.csv

**File:** `t4_loty.py`

### Description
Full ML preprocessing pipeline for the **airline passenger satisfaction dataset**:

| Step | Action |
|------|--------|
| 1 | Load CSV, display sample |
| 2 | Print row count before cleaning |
| 3 | Drop `Unnamed: 0`, `id`, columns with >20% nulls |
| 4 | Drop rows with `NaN` |
| 5 | Print row count after |
| 6 | Print first 30 rows |
| 7 | `LabelEncoder` on `Gender`, `Customer Type`, `Type of Travel`, `Class`, `satisfaction` |
| 8 | Print first 30 rows after encoding |
| 9 | Stratified split: **60% / 20% / 20%** |
| 10 | `StandardScaler` + optional SMOTE |

### Target column
`satisfaction` (binary: 0 = neutral or dissatisfied, 1 = satisfied)

### How to run
```bash
python t4_loty.py
```

---

## Homework6

**File:** `homework6.py`

### Description
Runs **4 classifiers** on the preprocessed `loty.csv` data and compares results:

| Classifier | Library class |
|-----------|--------------|
| k-Nearest Neighbours (k=5) | `sklearn.neighbors.KNeighborsClassifier` |
| Naive Bayes (Gaussian) | `sklearn.naive_bayes.GaussianNB` |
| Decision Tree (max_depth=8) | `sklearn.tree.DecisionTreeClassifier` |
| Support Vector Machine (RBF) | `sklearn.svm.SVC` |

**Output per classifier:**
- Validation accuracy
- Test accuracy
- F1 score (weighted)
- Precision & Recall
- Confusion matrix
- Full classification report

**Final summary table** sorted by test accuracy, with the best classifier highlighted.

### How to run
```bash
python homework6.py
```

### Dependencies
```
pip install pandas scikit-learn
```

---

## Requirements

```
Python 3.10+
numpy
pandas
scikit-learn
imbalanced-learn   (optional, for SMOTE)
```

---

## Project Structure

```
.
├── t1.py           # T1  — NumPy piecewise function + border rotation
├── t2.py           # T2  — NumPy above-diagonal fill + column shift by sum
├── t3.py           # T3  — NumPy border fill + column shift by first/last
├── t4_pogoda.py    # T4a — Pandas ML preprocessing (weather)
├── t4_loty.py      # T4b — Pandas ML preprocessing (flights)
├── homework6.py    # Homework6 — 4-classifier comparison on loty.csv
├── pogoda.csv      # Input data for T4a
├── loty.csv        # Input data for T4b / Homework6
└── README_9.md     # This file
```
