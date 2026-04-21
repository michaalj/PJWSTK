# Z6 - Create an N x N 2D list (identity matrix: 1 on main diagonal, 0 elsewhere).
#       Compute the sum of elements on the diagonal.

N = 5  # change as needed

matrix = [[1 if i == j else 0 for j in range(N)] for i in range(N)]

print(f"Identity matrix ({N} x {N}):\n")
for row in matrix:
    print("  " + "  ".join(str(v) for v in row))

diagonal_sum = sum(matrix[i][i] for i in range(N))
print(f"\nSum of main diagonal: {diagonal_sum}")
