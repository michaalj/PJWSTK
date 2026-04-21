import matplotlib.pyplot as plt
import numpy as np

g = 9.81
alpha = np.radians(45)
initial_condition = np.zeros(4)
dt = 0.1
T = 5.0
m = 1.0
r = 2.0

inertia_ball = 2 / 5 * m * r ** 2
inertia_sphere = 2 / 3 * m * r ** 2

def midpoint(y, dt, derivative_func, g, alpha, I, m, r):
    k1 = derivative_func(y, g, alpha, I, m, r)
    k2 = derivative_func(y + 0.5 * dt * k1, g, alpha, I, m, r)
    return y + dt * k2

def generate_trajectory(gravity, slope_angle, initial_conditions, time_step, total_time, mass, radius, inertia, motion_equation):
    num_steps = int(total_time / time_step)
    state_matrix = np.zeros((4, num_steps))
    time_vector = np.linspace(0, total_time, num_steps)
    state_matrix[:, 0] = initial_conditions
    for step in range(1, num_steps):
        state_matrix[:, step] = midpoint(state_matrix[:, step - 1], time_step, motion_equation, gravity, slope_angle, inertia, mass, radius)
    return time_vector, state_matrix

def calculate_motion(state, gravity, slope_angle, inertia, mass, radius):
    position, linear_velocity, rotation_angle, angular_velocity = state
    linear_acceleration = (gravity * np.sin(slope_angle)) / (1 + inertia / (mass * radius ** 2))
    angular_acceleration = linear_acceleration / radius
    return np.array([linear_velocity, linear_acceleration, angular_velocity, angular_acceleration])

t, y_ball = generate_trajectory(g, alpha, initial_condition, dt, T, m, r, inertia_ball, calculate_motion)
t, y_sphere = generate_trajectory(g, alpha, initial_condition, dt, T, m, r, inertia_sphere, calculate_motion)

plt.figure(figsize=(12, 6))

plt.subplot(1, 2, 1)
plt.plot(t, y_ball[0, :], label="Ball")
plt.plot(t, y_sphere[0, :], label="Sphere")
plt.xlabel("Time [s]")
plt.ylabel("Position [m]")
plt.title("Linear Position Over Time")
plt.legend()

plt.subplot(1, 2, 2)
plt.plot(t, y_ball[2, :], label="Ball")
plt.plot(t, y_sphere[2, :], label="Sphere")
plt.xlabel("Time [s]")
plt.ylabel("Rotational Angle [rad]")
plt.title("Rotational Angle Over Time")
plt.legend()

plt.tight_layout()
plt.show()
