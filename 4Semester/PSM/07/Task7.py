import numpy as np
import matplotlib.pyplot as plt

T_top = 200
T_bottom = 150
T_left = 100
T_right = 50

n = 41
A = np.zeros((n**2, n**2))
b = np.zeros(n**2)

dx = 1 / (n - 1)
dy = 1 / (n - 1)

for i in range(n):
    for j in range(n):
        k = i + j * n
        A[k, k] = -2 / dx**2 - 2 / dy**2
        if i > 0:
            A[k, k-1] = 1 / dx**2
        if i < n-1:
            A[k, k+1] = 1 / dx**2
        if j > 0:
            A[k, k-n] = 1 / dy**2
        if j < n-1:
            A[k, k+n] = 1 / dy**2
        if i == 0:
            b[k] -= T_left / dx**2
        if i == n-1:
            b[k] -= T_right / dx**2
        if j == 0:
            b[k] -= T_bottom / dy**2
        if j == n-1:
            b[k] -= T_top / dy**2

T = np.linalg.solve(A, b).reshape(n, n)

plt.imshow(T, cmap="hot", origin="lower")
plt.colorbar(label="Temperature")
plt.xlabel("x")
plt.ylabel("y")
plt.title("Temperature Distribution Inside the Plate")
plt.show()
