# Z3 (part 1) - Check whether three positive numbers a, b, c form a Pythagorean triple
#
# A Pythagorean triple satisfies: a² + b² = c²  (where c is the largest side)
# We sort the values so the user can enter them in any order.

def is_pythagorean_triple(a: float, b: float, c: float) -> bool:
    """Return True if (a, b, c) is a Pythagorean triple."""
    sides = sorted([a, b, c])          # ensure c is the hypotenuse
    return sides[0]**2 + sides[1]**2 == sides[2]**2


def get_positive_float(prompt: str) -> float:
    """Read a strictly positive float from the user."""
    while True:
        try:
            value = float(input(prompt))
            if value > 0:
                return value
            print("  [!] Value must be greater than 0. Try again.")
        except ValueError:
            print("  [!] Invalid input. Enter a numeric value.")


def main() -> None:
    print("=== Pythagorean Triple Checker ===")
    print("All values must be positive (a > 0, b > 0, c > 0)\n")

    a = get_positive_float("Enter a: ")
    b = get_positive_float("Enter b: ")
    c = get_positive_float("Enter c: ")

    if is_pythagorean_triple(a, b, c):
        print(f"\n✔  ({a}, {b}, {c}) IS a Pythagorean triple.")
    else:
        print(f"\n✘  ({a}, {b}, {c}) is NOT a Pythagorean triple.")


if __name__ == "__main__":
    main()
