# Z4 - Extended ComplexNumber class with full operator overloading:
#   ==, !=, subtraction (complex-scalar, scalar-complex), negation,
#   multiplication (complex*complex, complex*scalar, scalar*complex),
#   division (complex/complex → None if divisor==0, complex/scalar, scalar/complex),
#   modulus (abs), argument, exponential form string.

import math


class ComplexNumber:
    """
    Full-featured complex number: re + im*i
    Supports Python operator overloading for arithmetic and comparison.
    """

    def __init__(self, re: float, im: float = 0.0) -> None:
        self.re = float(re)
        self.im = float(im)

    # ── String representations ───────────────────────────────────────────────

    def __str__(self) -> str:
        sign = "+" if self.im >= 0 else "-"
        return f"{self.re} {sign} {abs(self.im)}i"

    def __repr__(self) -> str:
        return f"ComplexNumber({self.re}, {self.im})"

    def exponential_form(self) -> str:
        """Return the exponential (polar) form: r·exp(j·θ)"""
        r     = abs(self)
        theta = self.argument()
        return f"{r:.4f}exp(j{theta:.4f})"

    # ── Comparison ───────────────────────────────────────────────────────────

    def __eq__(self, other: object) -> bool:
        if isinstance(other, ComplexNumber):
            return self.re == other.re and self.im == other.im
        if isinstance(other, (int, float)):
            return self.im == 0 and self.re == other
        return NotImplemented

    def __ne__(self, other: object) -> bool:
        result = self.__eq__(other)
        return result if result is NotImplemented else not result

    # ── Negation ─────────────────────────────────────────────────────────────

    def __neg__(self) -> "ComplexNumber":
        return ComplexNumber(-self.re, -self.im)

    # ── Addition ─────────────────────────────────────────────────────────────

    def __add__(self, other: "ComplexNumber | int | float") -> "ComplexNumber":
        if isinstance(other, ComplexNumber):
            return ComplexNumber(self.re + other.re, self.im + other.im)
        return ComplexNumber(self.re + other, self.im)

    def __radd__(self, other: "int | float") -> "ComplexNumber":
        return ComplexNumber(self.re + other, self.im)

    # ── Subtraction ──────────────────────────────────────────────────────────

    def __sub__(self, other: "ComplexNumber | int | float") -> "ComplexNumber":
        if isinstance(other, ComplexNumber):
            return ComplexNumber(self.re - other.re, self.im - other.im)
        return ComplexNumber(self.re - other, self.im)

    def __rsub__(self, other: "int | float") -> "ComplexNumber":
        return ComplexNumber(other - self.re, -self.im)

    # ── Multiplication ───────────────────────────────────────────────────────

    def __mul__(self, other: "ComplexNumber | int | float") -> "ComplexNumber":
        if isinstance(other, ComplexNumber):
            return ComplexNumber(
                self.re * other.re - self.im * other.im,
                self.re * other.im + self.im * other.re,
            )
        return ComplexNumber(self.re * other, self.im * other)

    def __rmul__(self, other: "int | float") -> "ComplexNumber":
        return ComplexNumber(self.re * other, self.im * other)

    # ── Division ─────────────────────────────────────────────────────────────

    def __truediv__(self, other: "ComplexNumber | int | float") -> "ComplexNumber | None":
        if isinstance(other, ComplexNumber):
            denom = other.re**2 + other.im**2
            if denom == 0:
                return None          # division by zero → None
            re = (self.re * other.re + self.im * other.im) / denom
            im = (self.im * other.re - self.re * other.im) / denom
            return ComplexNumber(re, im)
        if other == 0:
            return None
        return ComplexNumber(self.re / other, self.im / other)

    def __rtruediv__(self, other: "int | float") -> "ComplexNumber | None":
        denom = self.re**2 + self.im**2
        if denom == 0:
            return None
        re =  other * self.re / denom
        im = -other * self.im / denom
        return ComplexNumber(re, im)

    # ── Modulus & argument ────────────────────────────────────────────────────

    def __abs__(self) -> float:
        """Return |z| = √(re² + im²)."""
        return math.sqrt(self.re**2 + self.im**2)

    def argument(self) -> float:
        """Return arg(z) = atan2(im, re) in radians."""
        return math.atan2(self.im, self.re)

    # ── Static helpers ────────────────────────────────────────────────────────

    @staticmethod
    def add(z1: "ComplexNumber", z2: "ComplexNumber") -> "ComplexNumber":
        return z1 + z2

    @staticmethod
    def multiply(z1: "ComplexNumber", z2: "ComplexNumber") -> "ComplexNumber":
        return z1 * z2


# ── Demo ──────────────────────────────────────────────────────────────────────

def demo(label: str, result: object) -> None:
    print(f"  {label:<40} = {result}")


def main() -> None:
    print("=== ComplexNumber Full Operator Demo (Z4) ===\n")

    z1 = ComplexNumber(3, 4)
    z2 = ComplexNumber(1, -2)
    z3 = ComplexNumber(0, 0)

    print(f"  z1 = {z1}")
    print(f"  z2 = {z2}\n")

    demo("z1 == z2",           z1 == z2)
    demo("z1 != z2",           z1 != z2)
    demo("z1 == ComplexNumber(3,4)", z1 == ComplexNumber(3, 4))
    demo("-z1",                -z1)
    demo("z1 + z2",            z1 + z2)
    demo("z1 - z2",            z1 - z2)
    demo("z1 - 5",             z1 - 5)
    demo("5 - z1",             5 - z1)
    demo("z1 * z2",            z1 * z2)
    demo("z1 * 3",             z1 * 3)
    demo("3 * z1",             3 * z1)
    demo("z1 / z2",            z1 / z2)
    demo("z1 / z3 (div by 0)", z1 / z3)
    demo("z1 / 2",             z1 / 2)
    demo("2 / z1",             2 / z1)
    demo("|z1|",               abs(z1))
    demo("arg(z1) [rad]",      f"{z1.argument():.4f}")
    demo("z1 exponential form", z1.exponential_form())

    # Verify: 3 + 4i → |z| = 5, arg ≈ 0.9273
    print(f"\n  Expected |z1| = 5.0   → {abs(z1):.4f}  {'✔' if abs(abs(z1)-5)<1e-9 else '✘'}")


if __name__ == "__main__":
    main()
