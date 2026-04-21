# Z4 - Create two N x N matrices A (random values from <-5, 14>) and
#       B (random values from <1, 10>), then compute their product C = A * B.

import random

N = 4  # matrix size (change as needed)

def make_matrix(n: int, low: int, high: int) -> list[list[int]]:
    """Generate an n x n matrix with random integers in [low, high]."""
    return [[random.randint(low, high) for _ in range(n)] for _ in range(n)]

def multiply_matrices(A: list, B: list, n: int) -> list[list[int]]:
    """Standard O(n³) matrix multiplication."""
    C = [[0] * n for _ in range(n)]
    for i in range(n):
        for j in range(n):
            for k in range(n):
                C[i][j] += A[i][k] * B[k][j]
    return C

def print_matrix(name: str, M: list) -> None:
    print(f"\nMatrix {name}:")
    for row in M:
        print("  " + "  ".join(f"{val:6}" for val in row))


A = make_matrix(N, -5, 14)
B = make_matrix(N, 1, 10)
C = multiply_matrices(A, B, N)

print_matrix("A", A)
print_matrix("B", B)
print_matrix("C = A * B", C)
