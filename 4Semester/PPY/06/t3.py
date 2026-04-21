# Z3 - Two factorial functions: iterative and recursive.
#       Both are tested and compared with math.factorial.

import math


def factorial_iterative(n: int) -> int:
    """Compute n! iteratively using a for loop."""
    if n < 0:
        raise ValueError("Factorial is not defined for negative numbers.")
    result = 1
    for i in range(2, n + 1):
        result *= i
    return result


def factorial_recursive(n: int) -> int:
    """Compute n! recursively."""
    if n < 0:
        raise ValueError("Factorial is not defined for negative numbers.")
    if n == 0 or n == 1:
        return 1
    return n * factorial_recursive(n - 1)


def get_nonneg_int(prompt: str) -> int:
    while True:
        try:
            n = int(input(prompt))
            if n >= 0:
                return n
            print("  [!] n must be >= 0.")
        except ValueError:
            print("  [!] Invalid input. Enter an integer.")


def main() -> None:
    print("=== Factorial: Iterative vs Recursive ===\n")

    n = get_nonneg_int("Enter n: ")

    iter_result = factorial_iterative(n)
    rec_result  = factorial_recursive(n)
    lib_result  = math.factorial(n)

    print(f"\n  n = {n}")
    print(f"  Iterative          : {n}! = {iter_result}")
    print(f"  Recursive          : {n}! = {rec_result}")
    print(f"  math.factorial({n:2}) : {n}! = {lib_result}")
    print(f"\n  All results match  : {iter_result == rec_result == lib_result}")

    # --- Comparison table for n = 0..15 ---
    print("\nComparison table (n = 0 to 15):")
    print(f"  {'n':>4}  {'Iterative':>20}  {'Recursive':>20}  {'math.factorial':>20}")
    print("  " + "-" * 68)
    for i in range(16):
        it = factorial_iterative(i)
        re = factorial_recursive(i)
        li = math.factorial(i)
        match = "✔" if it == re == li else "✘"
        print(f"  {i:>4}  {it:>20}  {re:>20}  {li:>20}  {match}")


if __name__ == "__main__":
    main()
