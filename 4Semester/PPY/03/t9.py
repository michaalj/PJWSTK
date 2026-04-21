# Z9 - Fill A[N][N]:
#       - Border elements: random from <0, 10>
#       - Interior elements: random from <-5, 5>
#   a) Zero out border elements greater than the largest value strictly above
#      the main diagonal.
#   b) Cyclically rotate (shift) border elements clockwise by X positions
#      (X provided by the user).

import random

N = 5  # change as needed


# ── Helpers ──────────────────────────────────────────────────────────────────

def make_matrix(n: int) -> list[list[int]]:
    M = []
    for i in range(n):
        row = []
        for j in range(n):
            if i == 0 or i == n - 1 or j == 0 or j == n - 1:
                row.append(random.randint(0, 10))
            else:
                row.append(random.randint(-5, 5))
        M.append(row)
    return M


def print_matrix(title: str, M: list) -> None:
    print(f"\n{title}")
    for row in M:
        print("  " + "  ".join(f"{v:4}" for v in row))


def get_border_indices(n: int) -> list[tuple[int, int]]:
    """Return border indices in clockwise order starting from (0,0)."""
    indices = []
    # Top row left to right
    for j in range(n):
        indices.append((0, j))
    # Right column top+1 to bottom
    for i in range(1, n):
        indices.append((i, n - 1))
    # Bottom row right-1 to left
    for j in range(n - 2, -1, -1):
        indices.append((n - 1, j))
    # Left column bottom-1 to top+1
    for i in range(n - 2, 0, -1):
        indices.append((i, 0))
    return indices


# ── Build matrix ─────────────────────────────────────────────────────────────

A = make_matrix(N)
print_matrix("Original matrix A:", A)

# ── a) Zero border elements > max value strictly above main diagonal ─────────

above_diag = [A[i][j] for i in range(N) for j in range(N) if j > i]

if above_diag:
    max_above = max(above_diag)
    print(f"\nLargest value above main diagonal: {max_above}")

    border_idx = get_border_indices(N)
    zeroed = 0
    for i, j in border_idx:
        if A[i][j] > max_above:
            A[i][j] = 0
            zeroed += 1
    print(f"Border elements zeroed (> {max_above}): {zeroed}")
    print_matrix("Matrix A after step (a):", A)
else:
    print("\nNo elements above diagonal.")

# ── b) Cyclically rotate border elements clockwise by X positions ─────────

while True:
    try:
        X = int(input("\nEnter X (number of clockwise rotation steps): "))
        break
    except ValueError:
        print("  [!] Please enter an integer.")

border_idx = get_border_indices(N)
border_vals = [A[i][j] for i, j in border_idx]

# Rotate right by X
X = X % len(border_vals)            # handle X > border length
rotated = border_vals[-X:] + border_vals[:-X] if X else border_vals[:]

for (i, j), v in zip(border_idx, rotated):
    A[i][j] = v

print_matrix(f"Matrix A after rotating border by {X} step(s) clockwise:", A)
