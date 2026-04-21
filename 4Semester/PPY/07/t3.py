# Z3 - Class ComplexNumber storing a + bi (re, im).
#       Methods: modulus(), static add(), multiply().

import math


class ComplexNumber:
    """Represents a complex number re + im*i."""

    def __init__(self, re: float, im: float) -> None:
        self.re = re
        self.im = im

    def __str__(self) -> str:
        sign = "+" if self.im >= 0 else "-"
        return f"{self.re} {sign} {abs(self.im)}i"

    def __repr__(self) -> str:
        return f"ComplexNumber({self.re}, {self.im})"

    def modulus(self) -> float:
        """Return |a + bi| = √(re² + im²)."""
        return math.sqrt(self.re**2 + self.im**2)

    @staticmethod
    def add(z1: "ComplexNumber", z2: "ComplexNumber") -> "ComplexNumber":
        """Return z1 + z2."""
        return ComplexNumber(z1.re + z2.re, z1.im + z2.im)

    @staticmethod
    def multiply(z1: "ComplexNumber", z2: "ComplexNumber") -> "ComplexNumber":
        """Return z1 * z2 using (a+bi)(c+di) = (ac-bd) + (ad+bc)i."""
        re = z1.re * z2.re - z1.im * z2.im
        im = z1.re * z2.im + z1.im * z2.re
        return ComplexNumber(re, im)


def main() -> None:
    print("=== ComplexNumber Class Demo (Z3) ===\n")

    z1 = ComplexNumber(3, 4)
    z2 = ComplexNumber(1, -2)

    print(f"  z1 = {z1}")
    print(f"  z2 = {z2}")
    print(f"\n  |z1| = {z1.modulus():.4f}")
    print(f"  |z2| = {z2.modulus():.4f}")
    print(f"\n  z1 + z2 = {ComplexNumber.add(z1, z2)}")
    print(f"  z1 * z2 = {ComplexNumber.multiply(z1, z2)}")


if __name__ == "__main__":
    main()
