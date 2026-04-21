import numpy as np
import matplotlib.pyplot as plt

L = np.pi
N = 10
c = 1
dt = 0.01
t_steps = 1000
dx = L / N

x = np.linspace(0, L, N + 1)
y = np.zeros((N + 1, t_steps))
v = np.zeros((N + 1, t_steps))
a = np.zeros((N + 1, t_steps))

y[:, 0] = np.sin(x)
for t in range(0, t_steps - 1):
    a[1:-1, t] = (y[:-2, t] - 2 * y[1:-1, t] + y[2:, t]) / dx**2
    y_half = y[:, t] + 0.5 * dt * v[:, t]
    v_half = v[:, t] + 0.5 * dt * a[:, t]

    a_half = np.zeros_like(a[:, t])
    a_half[1:-1] = (y_half[:-2] - 2 * y_half[1:-1] + y_half[2:]) / dx**2

    y[1:-1, t + 1] = y[1:-1, t] + dt * v_half[1:-1]
    v[1:-1, t + 1] = v[1:-1, t] + dt * a_half[1:-1]

kinetic_energy = np.sum(0.5 * v ** 2 * dx, axis=0)
potential_energy = np.sum((y[1:] - y[:-1]) ** 2 / (2 * dx), axis=0)
total_energy = kinetic_energy + potential_energy

plt.plot(np.arange(t_steps) * dt, kinetic_energy, label="Kinetic Energy")
plt.plot(np.arange(t_steps) * dt, potential_energy, label="Potential Energy")
plt.plot(np.arange(t_steps) * dt, total_energy, label="Total Energy")
plt.xlabel("Time")
plt.ylabel("Energy")
plt.legend()
plt.show()
