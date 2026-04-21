import matplotlib.pyplot as plt
import math

G = 9.81

def improved_euler(x0, y0, v0, angle, q, m, dt, t_max):
    trajectory = []
    vx = v0 * math.cos(angle)
    vy = v0 * math.sin(angle)
    x, y, t = x0, y0, 0
    while t <= t_max:
        trajectory.append([x, y])
        ax = -q * vx / m
        ay = -G - q * vy / m
        vx_half = vx + 0.5 * ax * dt
        vy_half = vy + 0.5 * ay * dt
        ax_half = -q * vx_half / m
        ay_half = -G - q * vy_half / m
        vx += ax_half * dt
        vy += ay_half * dt
        x += vx_half * dt
        y += vy_half * dt
        t += dt
    return trajectory

def euler(x0, y0, v0, angle, q, m, dt, t_max):
    trajectory = []
    vx = v0 * math.cos(angle)
    vy = v0 * math.sin(angle)
    x, y, t = x0, y0, 0
    while t <= t_max:
        trajectory.append([x, y])
        ax = -q * vx / m
        ay = -G - q * vy / m
        vx += ax * dt
        vy += ay * dt
        x += vx * dt
        y += vy * dt
        t += dt
    return trajectory

def main():
    x0, y0, v0, angle = 0, 0, 50, math.radians(50)
    q, m, dt, t_max = 0, 5, 0.1, 10

    euler_trajectory = euler(x0, y0, v0, angle, q, m, dt, t_max)
    improved_euler_trajectory = improved_euler(x0, y0, v0, angle, q, m, dt, t_max)

    fig, ax = plt.subplots()
    ax.plot([p[0] for p in euler_trajectory], [p[1] for p in euler_trajectory], label="Euler Method")
    ax.plot([p[0] for p in improved_euler_trajectory], [p[1] for p in improved_euler_trajectory],
            label="Improved Euler Method")
    ax.legend()
    ax.set_title(f"dt: {dt}  q: {q}  angle: {math.degrees(angle):.1f}°")
    ax.set_xlabel("x")
    ax.set_ylabel("y")
    plt.show()

if __name__ == "__main__":
    main()
