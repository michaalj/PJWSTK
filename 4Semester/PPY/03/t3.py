# Z3 - Create a nested tuple of size N x N (N = 10) filled with consecutive
#       integers, then compute the sum of elements on the main diagonal.

N = 10

# Build as nested tuples using a generator
matrix = tuple(
    tuple(i * N + j + 1 for j in range(N))
    for i in range(N)
)

print(f"Nested tuple ({N} x {N}):\n")
for row in matrix:
    print("  " + "  ".join(f"{val:4}" for val in row))

diagonal_sum = sum(matrix[i][i] for i in range(N))
print(f"\nMain diagonal elements: {[matrix[i][i] for i in range(N)]}")
print(f"Sum of main diagonal  : {diagonal_sum}")
