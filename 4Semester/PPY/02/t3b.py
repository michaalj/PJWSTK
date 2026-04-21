# Z3 (part 2) - Solve the quadratic equation ax² + bx + c = 0
#
# Cases:
#   discriminant > 0  →  two distinct real roots
#   discriminant = 0  →  one repeated real root
#   discriminant < 0  →  no real roots (complex roots displayed)

import math


def solve_quadratic(a: float, b: float, c: float) -> None:
    """Compute and print roots of ax² + bx + c = 0."""
    print(f"\n  Equation: ({a:.2f})x² + ({b:.2f})x + ({c:.2f}) = 0")

    if a == 0:
        print("  [!] Coefficient 'a' cannot be 0 (not a quadratic equation).")
        return

    discriminant = b**2 - 4 * a * c
    print(f"  Discriminant Δ = {discriminant:.2f}")

    if discriminant > 0:
        x1 = (-b + math.sqrt(discriminant)) / (2 * a)
        x2 = (-b - math.sqrt(discriminant)) / (2 * a)
        print(f"  Two distinct real roots:")
        print(f"    x1 = {x1:.2f}")
        print(f"    x2 = {x2:.2f}")
    elif discriminant == 0:
        x1 = -b / (2 * a)
        print(f"  One repeated real root:")
        print(f"    x1 = x2 = {x1:.2f}")
    else:
        real_part = -b / (2 * a)
        imag_part = math.sqrt(-discriminant) / (2 * a)
        print(f"  No real roots (complex roots):")
        print(f"    x1 = {real_part:.2f} + {imag_part:.2f}i")
        print(f"    x2 = {real_part:.2f} - {imag_part:.2f}i")


def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Invalid input. Enter a numeric value.")


def main() -> None:
    print("=== Quadratic Equation Solver: ax² + bx + c = 0 ===\n")
    a = get_float("Enter coefficient a: ")
    b = get_float("Enter coefficient b: ")
    c = get_float("Enter coefficient c: ")
    solve_quadratic(a, b, c)


if __name__ == "__main__":
    main()
