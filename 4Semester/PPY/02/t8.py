# Z8 - Print successive approximations of sin(x) using the Taylor series,
#       until the absolute value of the current term is less than epsilon eps.
#
#   sin(x) = Σ (-1)^i * x^(2i+1) / (2i+1)!   for i = 0, 1, 2, ...

import math


def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Invalid input. Enter a numeric value.")


def main() -> None:
    print("=== sin(x) Taylor Series Approximation ===\n")
    x   = get_float("Enter x (in radians): ")
    eps = get_float("Enter precision eps (e.g. 0.0001): ")

    approximation = 0.0
    i = 0

    print(f"\n{'Term #':>6}  {'Term value':>18}  {'Approximation':>20}  {'math.sin(x)':>15}")
    print("-" * 68)

    while True:
        term = ((-1)**i) * (x**(2*i + 1)) / math.factorial(2*i + 1)
        approximation += term

        print(f"{i:>6}  {term:>18.10f}  {approximation:>20.10f}  {math.sin(x):>15.10f}")

        if abs(term) < eps:
            break
        i += 1

    print(f"\nFinal approximation: {approximation:.10f}")
    print(f"math.sin({x})      : {math.sin(x):.10f}")
    print(f"Difference         : {abs(approximation - math.sin(x)):.2e}")


if __name__ == "__main__":
    main()
