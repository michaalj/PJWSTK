# Z2 - Class Fraction storing a/b (numerator and denominator).
#       Methods: reduce(), and static add(), subtract(), multiply(), divide().

import math


class Fraction:
    """Represents a rational number as numerator/denominator."""

    def __init__(self, numerator: int, denominator: int) -> None:
        if denominator == 0:
            raise ValueError("Denominator cannot be zero.")
        # Normalise sign: always keep denominator positive
        if denominator < 0:
            numerator, denominator = -numerator, -denominator
        self.numerator   = numerator
        self.denominator = denominator

    def __str__(self) -> str:
        if self.denominator == 1:
            return str(self.numerator)
        return f"{self.numerator}/{self.denominator}"

    def __repr__(self) -> str:
        return f"Fraction({self.numerator}, {self.denominator})"

    def reduce(self) -> "Fraction":
        """Return a new Fraction in its lowest terms."""
        gcd = math.gcd(abs(self.numerator), self.denominator)
        return Fraction(self.numerator // gcd, self.denominator // gcd)

    # ── Static arithmetic methods ────────────────────────────────────────────

    @staticmethod
    def add(f1: "Fraction", f2: "Fraction") -> "Fraction":
        """Return f1 + f2 in reduced form."""
        num = f1.numerator * f2.denominator + f2.numerator * f1.denominator
        den = f1.denominator * f2.denominator
        return Fraction(num, den).reduce()

    @staticmethod
    def subtract(f1: "Fraction", f2: "Fraction") -> "Fraction":
        """Return f1 - f2 in reduced form."""
        num = f1.numerator * f2.denominator - f2.numerator * f1.denominator
        den = f1.denominator * f2.denominator
        return Fraction(num, den).reduce()

    @staticmethod
    def multiply(f1: "Fraction", f2: "Fraction") -> "Fraction":
        """Return f1 * f2 in reduced form."""
        return Fraction(f1.numerator * f2.numerator,
                        f1.denominator * f2.denominator).reduce()

    @staticmethod
    def divide(f1: "Fraction", f2: "Fraction") -> "Fraction":
        """Return f1 / f2 in reduced form. Raises ZeroDivisionError if f2 == 0."""
        if f2.numerator == 0:
            raise ZeroDivisionError("Cannot divide by zero fraction.")
        return Fraction(f1.numerator * f2.denominator,
                        f1.denominator * f2.numerator).reduce()


def main() -> None:
    print("=== Fraction Class Demo ===\n")

    a = Fraction(3, 4)
    b = Fraction(2, 6)

    print(f"  a = {a}")
    print(f"  b = {b}  →  reduced: {b.reduce()}")

    print(f"\n  a + b = {Fraction.add(a, b)}")
    print(f"  a - b = {Fraction.subtract(a, b)}")
    print(f"  a * b = {Fraction.multiply(a, b)}")
    print(f"  a / b = {Fraction.divide(a, b)}")

    # Edge cases
    print("\n  Edge cases:")
    print(f"  5/10 reduced = {Fraction(5, 10).reduce()}")
    print(f"  -3/-4        = {Fraction(-3, -4)}")
    try:
        Fraction.divide(a, Fraction(0, 1))
    except ZeroDivisionError as e:
        print(f"  Divide by zero: {e}")


if __name__ == "__main__":
    main()
