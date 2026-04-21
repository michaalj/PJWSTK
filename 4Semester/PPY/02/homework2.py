# ZD2 - For x in {0.1, 0.2, ..., 1.0} and k user-supplied y values,
#        print arguments and values of the piecewise function:
#
#   f(x, y) = Σ(i=1..10) (x+y)^i / i!    if sin(x) > cos(y)
#           = x^5 + x^3*y^2 + y^4         otherwise

import math


def f(x: float, y: float) -> float:
    """Evaluate the piecewise function f(x, y)."""
    if math.sin(x) > math.cos(y):
        return sum((x + y)**i / math.factorial(i) for i in range(1, 11))
    else:
        return x**5 + x**3 * y**2 + y**4


def get_positive_int(prompt: str) -> int:
    """Read a positive integer from the user."""
    while True:
        try:
            value = int(input(prompt))
            if value > 0:
                return value
            print("  [!] Value must be a positive integer.")
        except ValueError:
            print("  [!] Invalid input. Enter an integer.")


def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Invalid input. Enter a numeric value.")


def main() -> None:
    print("=== Piecewise Function f(x, y) ===")
    print("  Branch 1 (sin(x) > cos(y)): f = Σ(i=1..10) (x+y)^i / i!")
    print("  Branch 2 (otherwise)       : f = x⁵ + x³y² + y⁴\n")

    k = get_positive_int("How many y values do you want to enter (k)? ")

    y_values = []
    for i in range(1, k + 1):
        y_values.append(get_float(f"  Enter y[{i}]: "))

    x_values = [round(0.1 * i, 1) for i in range(1, 11)]

    # Table header
    col_w = 14
    header = f"{'x':>{col_w}}" + "".join(f"{'y=' + str(y):>{col_w}}" for y in y_values)
    print("\n" + "=" * len(header))
    print(header)
    print("=" * len(header))

    for x in x_values:
        row = f"{x:>{col_w}.1f}"
        for y in y_values:
            result = f(x, y)
            row += f"{result:>{col_w}.4f}"
        print(row)

    print("=" * len(header))

    # Verbose output showing branch used
    print("\n--- Detailed output ---\n")
    for x in x_values:
        for y in y_values:
            branch = "Branch 1" if math.sin(x) > math.cos(y) else "Branch 2"
            result = f(x, y)
            print(f"  f({x:.1f}, {y}) = {result:.6f}   [{branch}]")


if __name__ == "__main__":
    main()
