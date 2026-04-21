# Z1 - Using NumPy:
#   - Fill n×n matrix A with random integers from <a, b>
#   - For elements LEFT of BOTH diagonals, compute f(x):
#       f(x) = x² - 3x      if x > -4
#       f(x) = 1/(sin(x)+4) otherwise
#   - Transpose A into B
#   - Rotate border elements of A counter-clockwise by 4 positions
#   - Print all matrices

import numpy as np


def is_left_of_both_diagonals_mask(n: int) -> np.ndarray:
    """Return boolean mask: True where element is left of both diagonals."""
    mask = np.zeros((n, n), dtype=bool)
    for i in range(n):
        for j in range(n):
            if j < i and j < (n - 1 - i):
                mask[i, j] = True
    return mask


def piecewise_f(x: float) -> float:
    """f(x) = x²-3x if x > -4, else 1/(sin(x)+4)."""
    if x > -4:
        return x**2 - 3*x
    else:
        return 1 / (np.sin(x) + 4)


def apply_piecewise(A: np.ndarray, mask: np.ndarray) -> np.ndarray:
    """Apply f element-wise to positions selected by mask. Returns float array."""
    result = A.astype(float).copy()
    for i in range(A.shape[0]):
        for j in range(A.shape[1]):
            if mask[i, j]:
                result[i, j] = piecewise_f(A[i, j])
    return result


def get_border_indices_ccw(n: int) -> list[tuple[int, int]]:
    """Return border indices in counter-clockwise order starting at (0,0)."""
    indices = []
    for i in range(n):        # left column top→bottom
        indices.append((i, 0))
    for j in range(1, n):     # bottom row left→right
        indices.append((n-1, j))
    for i in range(n-2, -1, -1):  # right column bottom→top
        indices.append((i, n-1))
    for j in range(n-2, 0, -1):   # top row right→left
        indices.append((0, j))
    return indices


def rotate_border_ccw(A: np.ndarray, steps: int) -> np.ndarray:
    """Rotate border elements counter-clockwise by `steps` positions (in-place copy)."""
    n = A.shape[0]
    result = A.copy()
    idx = get_border_indices_ccw(n)
    vals = [A[i, j] for i, j in idx]
    # Counter-clockwise rotation = shift right (rotate by +steps)
    rotated = vals[-steps:] + vals[:-steps]
    for (i, j), v in zip(idx, rotated):
        result[i, j] = v
    return result


def print_matrix(title: str, M: np.ndarray, fmt: str = "7.2f") -> None:
    print(f"\n{title}")
    for row in M:
        print("  " + "  ".join(f"{v:{fmt}}" for v in row))


def get_int(prompt: str) -> int:
    while True:
        try:
            return int(input(prompt))
        except ValueError:
            print("  [!] Enter an integer.")


def main() -> None:
    print("=== NumPy Matrix Task (Z1) ===\n")

    n = get_int("Enter matrix size n: ")
    a = get_int("Enter range lower bound a: ")
    b = get_int("Enter range upper bound b (> a): ")

    np.random.seed(42)
    A = np.random.randint(a, b + 1, size=(n, n))

    print_matrix("Original matrix A:", A, fmt="5d")

    # Apply piecewise function to elements left of both diagonals
    mask = is_left_of_both_diagonals_mask(n)
    A_f  = apply_piecewise(A, mask)
    print_matrix("A with f(x) applied left of both diagonals:", A_f)

    # Transpose
    B = A_f.T.copy()
    print_matrix("Matrix B = A^T (transpose):", B)

    # Rotate border counter-clockwise by 4
    A_rot = rotate_border_ccw(A_f, 4)
    print_matrix("Matrix A after border rotated CCW by 4:", A_rot)


if __name__ == "__main__":
    main()
