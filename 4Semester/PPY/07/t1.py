# Z1 - Class QuadraticFunction storing ax² + bx + c.
#       Method solve() returns the roots, handling all edge cases.

import math
from enum import Enum


class SolutionType(Enum):
    INFINITE   = "infinite solutions"
    NO_SOLUTION = "no solution"
    ONE_ROOT   = "one root"
    TWO_ROOTS  = "two roots"
    COMPLEX    = "complex roots (no real solutions)"


class QuadraticFunction:
    """Represents the function f(x) = ax² + bx + c."""

    def __init__(self, a: float, b: float, c: float) -> None:
        self.a = a
        self.b = b
        self.c = c

    def __str__(self) -> str:
        return f"f(x) = {self.a}x² + {self.b}x + {self.c}"

    def solve(self) -> tuple[SolutionType, list[float]]:
        """
        Return the roots of ax² + bx + c = 0.

        Returns:
            (SolutionType, list_of_roots)

        Edge cases:
            a=0, b=0, c=0 → infinite solutions
            a=0, b=0, c≠0 → no solution
            a=0, b≠0      → linear: x = -c/b  (one root)
            a≠0           → quadratic with discriminant check
        """
        a, b, c = self.a, self.b, self.c

        # Degenerate: not a quadratic at all
        if a == 0:
            if b == 0:
                if c == 0:
                    return SolutionType.INFINITE, []
                else:
                    return SolutionType.NO_SOLUTION, []
            else:
                # Linear equation: bx + c = 0
                return SolutionType.ONE_ROOT, [-c / b]

        # Standard quadratic
        discriminant = b**2 - 4 * a * c

        if discriminant > 0:
            x1 = (-b + math.sqrt(discriminant)) / (2 * a)
            x2 = (-b - math.sqrt(discriminant)) / (2 * a)
            return SolutionType.TWO_ROOTS, sorted([x1, x2])
        elif discriminant == 0:
            return SolutionType.ONE_ROOT, [-b / (2 * a)]
        else:
            return SolutionType.COMPLEX, []

    def print_solution(self) -> None:
        sol_type, roots = self.solve()
        print(f"\n  {self}")
        print(f"  Solution type : {sol_type.value}")
        if roots:
            for i, r in enumerate(roots, 1):
                print(f"  x{i} = {r:.6f}")
        elif sol_type == SolutionType.INFINITE:
            print("  Every real number is a solution.")
        elif sol_type == SolutionType.NO_SOLUTION:
            print("  No real solution exists.")
        elif sol_type == SolutionType.COMPLEX:
            a, b, c = self.a, self.b, self.c
            re = -b / (2 * a)
            im = math.sqrt(-(b**2 - 4 * a * c)) / (2 * a)
            print(f"  x1 = {re:.4f} + {im:.4f}i")
            print(f"  x2 = {re:.4f} - {im:.4f}i")


def main() -> None:
    print("=== QuadraticFunction Class Demo ===\n")

    test_cases = [
        (1, -5, 6),     # two roots: 2, 3
        (1, -2, 1),     # one root:  1
        (1,  0, 1),     # complex
        (0,  3, -9),    # linear: x = 3
        (0,  0,  0),    # infinite
        (0,  0,  5),    # no solution
        (2,  4,  2),    # one root: -1
    ]

    for a, b, c in test_cases:
        f = QuadraticFunction(a, b, c)
        f.print_solution()


if __name__ == "__main__":
    main()
