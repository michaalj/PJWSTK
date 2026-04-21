# ZD3 - N x N matrix A (N is a constant):
#
#   a) Fill elements ABOVE BOTH diagonals with random floats from
#      <-3*i - 1,  5*j + 4>  (where i, j are the element's row/col indices).
#      Fill ALL OTHER elements with random floats from <0, X>,
#      where X is user-supplied and must satisfy 1 < X < 7.
#
#   b) For each column:
#        - If the column sum > user-supplied threshold T:
#            shift the column UP cyclically by 2 positions.
#        - Otherwise:
#            shift the column DOWN cyclically by K positions (K is a constant).
#
#   c) Print matrix A before and after the shift.

import random

N = 5   # matrix size (constant)
K = 1   # constant downward shift amount


# ── Input validation ──────────────────────────────────────────────────────────

def get_x() -> float:
    """Read X with constraint 1 < X < 7."""
    while True:
        try:
            x = float(input("Enter X (must satisfy 1 < X < 7): "))
            if 1 < x < 7:
                return x
            print("  [!] X must be strictly between 1 and 7.")
        except ValueError:
            print("  [!] Invalid input.")


def get_threshold() -> float:
    """Read the column-sum threshold T."""
    while True:
        try:
            return float(input("Enter threshold T (column sum compared to T): "))
        except ValueError:
            print("  [!] Invalid input.")


# ── Diagonal helpers ──────────────────────────────────────────────────────────

def is_above_both_diagonals(i: int, j: int, n: int) -> bool:
    """
    True when (i, j) is strictly above BOTH the main diagonal AND anti-diagonal.
    Main diagonal:  j > i
    Anti-diagonal:  i + j < n - 1
    """
    return j > i and i + j < n - 1


# ── Matrix helpers ────────────────────────────────────────────────────────────

def build_matrix(n: int, x: float) -> list[list[float]]:
    M = []
    for i in range(n):
        row = []
        for j in range(n):
            if is_above_both_diagonals(i, j, n):
                low  = -3 * i - 1
                high =  5 * j + 4
                # Ensure low < high (swap if necessary)
                if low > high:
                    low, high = high, low
                row.append(random.uniform(low, high))
            else:
                row.append(random.uniform(0, x))
        M.append(row)
    return M


def print_matrix(title: str, M: list) -> None:
    print(f"\n{title}")
    for row in M:
        print("  " + "  ".join(f"{v:8.3f}" for v in row))


def cyclic_shift_column(M: list, col: int, n: int, direction: str, steps: int) -> None:
    """Shift a single column UP or DOWN cyclically by `steps` positions (in-place)."""
    column = [M[row][col] for row in range(n)]
    steps = steps % n
    if direction == "up":
        column = column[steps:] + column[:steps]
    else:  # down
        column = column[-steps:] + column[:-steps]
    for row in range(n):
        M[row][col] = column[row]


# ── Main ──────────────────────────────────────────────────────────────────────

def main() -> None:
    print("=== ZD3 — Matrix Fill & Cyclic Column Shift ===\n")

    X = get_x()
    T = get_threshold()

    A = build_matrix(N, X)

    print_matrix(f"Matrix A BEFORE shift (N={N}, X={X:.2f}):", A)

    # Print column sums for transparency
    col_sums = [sum(A[i][col] for i in range(N)) for col in range(N)]
    print(f"\nColumn sums: {[round(s, 3) for s in col_sums]}")
    print(f"Threshold T = {T}")

    # Shift each column
    for col in range(N):
        if col_sums[col] > T:
            cyclic_shift_column(A, col, N, "up", 2)
            print(f"  Column {col}: sum={col_sums[col]:.3f} > T  → shifted UP by 2")
        else:
            cyclic_shift_column(A, col, N, "down", K)
            print(f"  Column {col}: sum={col_sums[col]:.3f} ≤ T  → shifted DOWN by {K} (K)")

    print_matrix("Matrix A AFTER shift:", A)


if __name__ == "__main__":
    main()
