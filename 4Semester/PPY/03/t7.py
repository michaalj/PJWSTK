# Z7 - Create an N x N 2D list:
#       - Anti-diagonal (secondary diagonal): random integers from <-10, 10>
#       - All other positions: random integers from <0, 20>
#       Compute the mean of elements NOT on either diagonal.

import random

N = 6  # change as needed

def is_on_any_diagonal(i: int, j: int, n: int) -> bool:
    """Return True if (i, j) lies on the main or anti-diagonal."""
    return i == j or i + j == n - 1

matrix = []
for i in range(N):
    row = []
    for j in range(N):
        if i + j == N - 1:          # anti-diagonal
            row.append(random.randint(-10, 10))
        else:
            row.append(random.randint(0, 20))
    matrix.append(row)

def print_matrix(title: str, M: list) -> None:
    print(f"\n{title}")
    for row in M:
        print("  " + "  ".join(f"{v:4}" for v in row))

print_matrix(f"Matrix ({N} x {N}):", matrix)

# --- Mean of elements NOT on either diagonal ---
off_diag = [
    matrix[i][j]
    for i in range(N)
    for j in range(N)
    if not is_on_any_diagonal(i, j, N)
]

if off_diag:
    mean_off = sum(off_diag) / len(off_diag)
    print(f"\nElements not on any diagonal: {off_diag}")
    print(f"Mean of off-diagonal elements: {mean_off:.4f}")
else:
    print("\nAll elements are on diagonals (N <= 2).")
