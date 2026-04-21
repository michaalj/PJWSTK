# Z2 - Using NumPy:
#   - Fill n×n matrix A:
#       above BOTH diagonals → random from <-3i-1, 5j+4>
#       elsewhere            → random from <0, X>  (1 < X < 7, user-supplied)
#   - For each column:
#       if column sum > threshold T → shift column UP by 2 (cyclic)
#       else                         → shift column DOWN by K (K constant)
#   - Print A before and after

import numpy as np

K = 1   # constant downward shift


def is_above_both_diagonals(i: int, j: int, n: int) -> bool:
    return j > i and i + j < n - 1


def build_matrix(n: int, X: float) -> np.ndarray:
    A = np.zeros((n, n), dtype=float)
    for i in range(n):
        for j in range(n):
            if is_above_both_diagonals(i, j, n):
                low  = -3*i - 1
                high =  5*j + 4
                if low >= high:
                    low, high = high - 1, low + 1
                A[i, j] = np.random.uniform(low, high)
            else:
                A[i, j] = np.random.uniform(0, X)
    return A


def cyclic_shift_col(col: np.ndarray, direction: str, steps: int) -> np.ndarray:
    steps = steps % len(col)
    if direction == "up":
        return np.roll(col, -steps)
    return np.roll(col, steps)


def print_matrix(title: str, A: np.ndarray) -> None:
    print(f"\n{title}")
    for row in A:
        print("  " + "  ".join(f"{v:8.3f}" for v in row))


def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Enter a number.")


def get_int(prompt: str) -> int:
    while True:
        try:
            return int(input(prompt))
        except ValueError:
            print("  [!] Enter an integer.")


def main() -> None:
    print("=== NumPy Matrix Task (Z2) ===\n")

    n = get_int("Enter matrix size n (constant): ")

    X = None
    while X is None:
        X = get_float("Enter X (1 < X < 7): ")
        if not (1 < X < 7):
            print("  [!] X must be strictly between 1 and 7.")
            X = None

    T = get_float("Enter threshold T (column sum compared to T): ")

    np.random.seed(0)
    A = build_matrix(n, X)

    print_matrix("Matrix A BEFORE shift:", A)

    col_sums = A.sum(axis=0)
    print(f"\nColumn sums: {np.round(col_sums, 3)}")
    print(f"Threshold T = {T}")

    B = A.copy()
    for col in range(n):
        if col_sums[col] > T:
            B[:, col] = cyclic_shift_col(B[:, col], "up", 2)
            print(f"  Column {col}: sum={col_sums[col]:.3f} > T → shifted UP by 2")
        else:
            B[:, col] = cyclic_shift_col(B[:, col], "down", K)
            print(f"  Column {col}: sum={col_sums[col]:.3f} ≤ T → shifted DOWN by {K}")

    print_matrix("Matrix A AFTER shift:", B)


if __name__ == "__main__":
    main()
