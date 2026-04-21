# Z8 - Fill matrix X[N][N] with terms of the sequence 5n/(n+1) for n = 1, 2, 3, ...
#       Compute the sum of values on both diagonals (without double-counting centre).
#       Then reverse the order of elements on both diagonals
#       (swap first with last, second with second-to-last, etc.).

N = 5  # change as needed

# --- Fill matrix row by row, n starts at 1 ---
counter = 1
X = []
for i in range(N):
    row = []
    for j in range(N):
        row.append(5 * counter / (counter + 1))
        counter += 1
    X.append(row)

def print_matrix(title: str, M: list) -> None:
    print(f"\n{title}")
    for row in M:
        print("  " + "  ".join(f"{v:8.4f}" for v in row))

print_matrix("Matrix X (filled with 5n/(n+1)):", X)

# --- Collect diagonal indices ---
main_diag  = [(i, i)         for i in range(N)]
anti_diag  = [(i, N - 1 - i) for i in range(N)]

# Union without duplicates (centre cell counted once for odd N)
diag_set = list(dict.fromkeys(main_diag + anti_diag))

diag_sum = sum(X[i][j] for i, j in diag_set)
print(f"\nSum of diagonal elements: {diag_sum:.4f}")

# --- Reverse main diagonal ---
main_vals = [X[i][j] for i, j in main_diag]
main_vals.reverse()
for (i, j), v in zip(main_diag, main_vals):
    X[i][j] = v

# --- Reverse anti-diagonal ---
anti_vals = [X[i][j] for i, j in anti_diag]
anti_vals.reverse()
for (i, j), v in zip(anti_diag, anti_vals):
    X[i][j] = v

print_matrix("Matrix X after reversing diagonal elements:", X)
