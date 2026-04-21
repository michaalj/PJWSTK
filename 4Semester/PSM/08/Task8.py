import numpy as np
import matplotlib.pyplot as plt

A = 10
B = 25
C = 8 / 3
dt = 0.03
t_max = 1000
y0 = [1, 1, 1]

def ode_func(t, y, A, B, C):
    x, y, z = y
    dxdt = A * (y - x)
    dydt = x * (B - z) - y
    dzdt = x * y - C * z
    return [dxdt, dydt, dzdt]

def euler_method(ode_func, y0, A, B, C, dt, t_max):
    t_values = np.arange(0, t_max, dt)
    y_values = np.zeros((len(t_values), len(y0)))
    y_values[0] = y0
    for i in range(1, len(t_values)):
        t = t_values[i - 1]
        y = y_values[i - 1]
        dydt = ode_func(t, y, A, B, C)
        y_values[i] = y + np.array(dydt) * dt
    return t_values, y_values

def midpoint_method(ode_func, y0, A, B, C, dt, t_max):
    t_values = np.arange(0, t_max, dt)
    y_values = np.zeros((len(t_values), len(y0)))
    y_values[0] = y0
    for i in range(1, len(t_values)):
        t = t_values[i - 1]
        y = y_values[i - 1]
        k1 = np.array(ode_func(t, y, A, B, C))
        k2 = np.array(ode_func(t + 0.5 * dt, y + 0.5 * k1 * dt, A, B, C))
        y_values[i] = y + k2 * dt
    return t_values, y_values

def rk4_method(ode_func, y0, A, B, C, dt, t_max):
    t_values = np.arange(0, t_max, dt)
    y_values = np.zeros((len(t_values), len(y0)))
    y_values[0] = y0
    for i in range(1, len(t_values)):
        t = t_values[i - 1]
        y = y_values[i - 1]
        k1 = np.array(ode_func(t, y, A, B, C))
        k2 = np.array(ode_func(t + 0.5 * dt, y + 0.5 * k1 * dt, A, B, C))
        k3 = np.array(ode_func(t + 0.5 * dt, y + 0.5 * k2 * dt, A, B, C))
        k4 = np.array(ode_func(t + dt, y + k3 * dt, A, B, C))
        y_values[i] = y + (k1 + 2 * k2 + 2 * k3 + k4) * dt / 6
    return t_values, y_values

t_euler, y_euler = euler_method(ode_func, y0, A, B, C, dt, t_max)
t_midpoint, y_midpoint = midpoint_method(ode_func, y0, A, B, C, dt, t_max)
t_rk4, y_rk4 = rk4_method(ode_func, y0, A, B, C, dt, t_max)

fig, axes = plt.subplots(4, 1, figsize=(10, 24))

axes[0].plot(y_euler[:, 0], y_euler[:, 2], color='red', label='Euler Method', linewidth=0.3)
axes[0].set_title('Euler Method')
axes[0].set_xlabel('x')
axes[0].set_ylabel('z')
axes[0].legend()

axes[1].plot(y_midpoint[:, 0], y_midpoint[:, 2], color='green', label='Midpoint Method', linewidth=0.3)
axes[1].set_title('Midpoint Method')
axes[1].set_xlabel('x')
axes[1].set_ylabel('z')
axes[1].legend()

axes[2].plot(y_rk4[:, 0], y_rk4[:, 2], color='blue', label='RK4 Method', linewidth=0.3)
axes[2].set_title('RK4 Method')
axes[2].set_xlabel('x')
axes[2].set_ylabel('z')
axes[2].legend()

axes[3].plot(y_euler[:, 0], y_euler[:, 2], color='red', label='Euler Method', linewidth=0.3)
axes[3].plot(y_midpoint[:, 0], y_midpoint[:, 2], color='green', label='Midpoint Method', linewidth=0.3)
axes[3].plot(y_rk4[:, 0], y_rk4[:, 2], color='blue', label='RK4 Method', linewidth=0.3)
axes[3].set_title('Combined Methods')
axes[3].set_xlabel('x')
axes[3].set_ylabel('z')
axes[3].legend()

plt.tight_layout()
plt.show()
