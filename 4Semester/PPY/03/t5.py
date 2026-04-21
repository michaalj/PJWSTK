# Z5 - Fill table A[10][N] with random values from <-15, 15>.
#       Zero out border elements that are greater than the arithmetic mean
#       of all positive values in the entire table.

import random

ROWS = 10
COLS = 6  # N — adjust as needed

# --- Fill the table ---
A = [[random.randint(-15, 15) for _ in range(COLS)] for _ in range(ROWS)]

def print_table(title: str, table: list) -> None:
    print(f"\n{title}")
    for row in table:
        print("  " + "  ".join(f"{v:5}" for v in row))

print_table("Original table A:", A)

# --- Compute mean of positive values ---
positives = [A[i][j] for i in range(ROWS) for j in range(COLS) if A[i][j] > 0]

if not positives:
    print("\nNo positive values found — nothing to zero out.")
else:
    mean_positive = sum(positives) / len(positives)
    print(f"\nMean of positive values: {mean_positive:.4f}")

    # --- Zero out border elements greater than the mean ---
    def is_border(i: int, j: int) -> bool:
        return i == 0 or i == ROWS - 1 or j == 0 or j == COLS - 1

    zeroed = 0
    for i in range(ROWS):
        for j in range(COLS):
            if is_border(i, j) and A[i][j] > mean_positive:
                A[i][j] = 0
                zeroed += 1

    print(f"Elements zeroed out   : {zeroed}")
    print_table("Table A after zeroing border elements > mean:", A)
