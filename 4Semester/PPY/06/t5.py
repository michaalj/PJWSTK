# Z5 - Fill two matrices a[W][K] and b[W][K] with random values.
#       Provide functions for:
#         1. max_column_vector   — vector of max values from each column
#         2. swap_columns        — swap two columns by index
#         3. replace_row_max     — replace max element in each row with a given value
#       Print matrices row by row before and after each operation.

import random

W = 4   # rows    (constant)
K = 5   # columns (constant)


# ── Matrix utilities ──────────────────────────────────────────────────────────

def make_matrix(w: int, k: int, low: int, high: int) -> list[list[int]]:
    return [[random.randint(low, high) for _ in range(k)] for _ in range(w)]


def print_matrix(title: str, M: list[list]) -> None:
    print(f"\n{title}")
    for row in M:
        print("  " + "  ".join(f"{v:5}" for v in row))


def copy_matrix(M: list[list]) -> list[list]:
    return [row[:] for row in M]


# ── Function 1: Max column vector ─────────────────────────────────────────────

def max_column_vector(M: list[list], w: int, k: int) -> list:
    """Return a list where each element is the max value of that column."""
    return [max(M[i][j] for i in range(w)) for j in range(k)]


# ── Function 2: Swap two columns ──────────────────────────────────────────────

def swap_columns(M: list[list], col1: int, col2: int) -> None:
    """Swap columns col1 and col2 in-place."""
    for row in M:
        row[col1], row[col2] = row[col2], row[col1]


# ── Function 3: Replace max element in each row with a given value ────────────

def replace_row_max(M: list[list], replacement: int) -> None:
    """Replace the maximum element in each row with `replacement` (in-place)."""
    for row in M:
        max_val = max(row)
        max_idx = row.index(max_val)
        row[max_idx] = replacement


# ── Main demo ─────────────────────────────────────────────────────────────────

def demo(name: str, M: list[list]) -> None:
    print(f"\n{'=' * 55}")
    print(f"  Matrix {name}  ({W} rows × {K} cols)")
    print(f"{'=' * 55}")
    print_matrix("Original:", M)

    # 1. Max column vector
    col_max = max_column_vector(M, W, K)
    print(f"\n  Max column vector: {col_max}")

    # 2. Swap columns 0 and K-1
    M2 = copy_matrix(M)
    swap_columns(M2, 0, K - 1)
    print_matrix(f"After swapping column 0 and column {K-1}:", M2)

    # 3. Replace max element in each row with 0
    M3 = copy_matrix(M)
    replace_row_max(M3, 0)
    print_matrix("After replacing max element in each row with 0:", M3)


def main() -> None:
    print("=== Matrix Operations (Z5) ===")
    A = make_matrix(W, K, -15, 15)
    B = make_matrix(W, K, -20, 20)
    demo("A  (range <-15, 15>)", A)
    demo("B  (range <-20, 20>)", B)


if __name__ == "__main__":
    main()
