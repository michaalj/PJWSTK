# Z3 - Using NumPy:
#   - Fill n×n matrix A:
#       BORDER elements → random from <2i-4, 4j+5>
#       interior        → random from <0, X>  (2 < X < 8, user-supplied)
#   - For each column:
#       if first element < last element → shift column UP by 1 (cyclic)
#       else                             → shift column DOWN by K (K constant)
#   - Print A before and after

import numpy as np

K = 2   # constant downward shift


def is_border(i: int, j: int, n: int) -> bool:
    return i == 0 or i == n - 1 or j == 0 or j == n - 1


def build_matrix(n: int, X: float) -> np.ndarray:
    A = np.zeros((n, n), dtype=float)
    for i in range(n):
        for j in range(n):
            if is_border(i, j, n):
                low  = 2*i - 4
                high = 4*j + 5
                if low >= high:
                    low, high = high - 1, low + 1
                A[i, j] = np.random.uniform(low, high)
            else:
                A[i, j] = np.random.uniform(0, X)
    return A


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
    print("=== NumPy Matrix Task (Z3) ===\n")

    n = get_int("Enter matrix size n (constant): ")

    X = None
    while X is None:
        X = get_float("Enter X (2 < X < 8): ")
        if not (2 < X < 8):
            print("  [!] X must be strictly between 2 and 8.")
            X = None

    np.random.seed(7)
    A = build_matrix(n, X)

    print_matrix("Matrix A BEFORE shift:", A)

    B = A.copy()
    for col in range(n):
        first = B[0, col]
        last  = B[n - 1, col]
        if first < last:
            B[:, col] = np.roll(B[:, col], -1)   # cyclic UP by 1
            print(f"  Column {col}: first({first:.3f}) < last({last:.3f}) → shifted UP by 1")
        else:
            B[:, col] = np.roll(B[:, col], K)    # cyclic DOWN by K
            print(f"  Column {col}: first({first:.3f}) ≥ last({last:.3f}) → shifted DOWN by {K}")

    print_matrix("Matrix A AFTER shift:", B)


if __name__ == "__main__":
    main()
