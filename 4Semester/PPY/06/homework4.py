# ZD4 - Two n×n matrices of Car records {brand, year, price}.
#        Operations (applied to BOTH matrices via reusable functions):
#
#   a) For each column:
#        WHILE price of last car in column > price of first car in column:
#          Add price of youngest non-border car to all non-last cars in that column.
#        (Skip last element — never increase it.)
#
#   b) Print cars whose brand contains neither 'f' nor 'z'
#      AND whose price < price of the oldest car ABOVE both diagonals.
#
#   c) Increase prices of the TWO cheapest cars on both diagonals by 15%.

import random
from dataclasses import dataclass
from copy import deepcopy

# ── Car record ────────────────────────────────────────────────────────────────

BRANDS = [
    "Toyota", "BMW", "Ford", "Volvo", "Kios",
    "Nissino", "Ferton", "Hino", "Opel", "Rover",
    "Peugeot", "Renult", "Suzuki", "Mitsu", "Hyun",
    "Skoda", "Lexus", "Infiniti", "Porsche", "Jeep",
]

@dataclass
class Car:
    brand: str
    year:  int
    price: float

    def __str__(self) -> str:
        return f"{self.brand:<12} {self.year}  ${self.price:>10,.2f}"


# ── Helpers ───────────────────────────────────────────────────────────────────

def make_car_matrix(n: int) -> list[list[Car]]:
    return [
        [Car(random.choice(BRANDS), random.randint(2000, 2024), random.uniform(5000, 80000))
         for _ in range(n)]
        for _ in range(n)
    ]


def is_border(i: int, j: int, n: int) -> bool:
    return i == 0 or i == n - 1 or j == 0 or j == n - 1


def is_on_either_diagonal(i: int, j: int, n: int) -> bool:
    return i == j or i + j == n - 1


def is_above_both_diagonals(i: int, j: int, n: int) -> bool:
    """Strictly above both the main diagonal and anti-diagonal."""
    return i < j and i + j < n - 1


def print_matrix(title: str, M: list[list[Car]], n: int) -> None:
    print(f"\n{title}")
    for idx, row in enumerate(M):
        print(f"  Row {idx}: " + "  |  ".join(str(c) for c in row))


# ── Operation a) ──────────────────────────────────────────────────────────────

def operation_a(M: list[list[Car]], n: int) -> None:
    """
    For each column: while last.price > first.price,
    add youngest non-border car's price to all non-last cars in column.
    """
    non_border_cars = [
        M[i][j]
        for i in range(n) for j in range(n)
        if not is_border(i, j, n)
    ]

    if not non_border_cars:
        print("  [op-a] No non-border cars available.")
        return

    youngest = max(non_border_cars, key=lambda c: c.year)
    bonus = youngest.price

    for col in range(n):
        iterations = 0
        max_iter = 1000       # safety cap to prevent infinite loop
        while M[n - 1][col].price > M[0][col].price and iterations < max_iter:
            for row in range(n - 1):   # skip last element
                M[row][col].price += bonus
            iterations += 1


# ── Operation b) ──────────────────────────────────────────────────────────────

def operation_b(M: list[list[Car]], n: int) -> None:
    """
    Print cars: brand has neither 'f' nor 'z'
    AND price < price of oldest car ABOVE both diagonals.
    """
    above_both = [
        M[i][j]
        for i in range(n) for j in range(n)
        if is_above_both_diagonals(i, j, n)
    ]

    if not above_both:
        print("  [op-b] No cars above both diagonals.")
        return

    oldest_above = min(above_both, key=lambda c: c.year)
    threshold = oldest_above.price

    print(f"\n  [op-b] Oldest car above both diagonals: {oldest_above}")
    print(f"         Price threshold = ${threshold:,.2f}")
    print(f"  Cars with brand not containing 'f' or 'z' AND price < ${threshold:,.2f}:")

    found = False
    for i in range(n):
        for j in range(n):
            c = M[i][j]
            brand_lower = c.brand.lower()
            if 'f' not in brand_lower and 'z' not in brand_lower and c.price < threshold:
                print(f"    [{i},{j}] {c}")
                found = True
    if not found:
        print("    None found.")


# ── Operation c) ──────────────────────────────────────────────────────────────

def operation_c(M: list[list[Car]], n: int) -> None:
    """Increase prices of the TWO cheapest diagonal cars by 15%."""
    diag_cells = [
        (i, j)
        for i in range(n) for j in range(n)
        if is_on_either_diagonal(i, j, n)
    ]
    diag_cells_sorted = sorted(diag_cells, key=lambda ij: M[ij[0]][ij[1]].price)
    bottom2 = diag_cells_sorted[:2]

    print("\n  [op-c] Increasing prices of the 2 cheapest diagonal cars by 15%:")
    for i, j in bottom2:
        old = M[i][j].price
        M[i][j].price *= 1.15
        print(f"    [{i},{j}] {M[i][j].brand}: ${old:,.2f} → ${M[i][j].price:,.2f}")


# ── Apply all operations to one matrix ───────────────────────────────────────

def process_matrix(name: str, M: list[list[Car]], n: int) -> None:
    print(f"\n{'#' * 60}")
    print(f"  PROCESSING MATRIX {name}")
    print(f"{'#' * 60}")

    print_matrix(f"Matrix {name} — BEFORE operations:", M, n)

    operation_a(M, n)
    print_matrix(f"Matrix {name} — after operation (a):", M, n)

    operation_b(M, n)

    operation_c(M, n)
    print_matrix(f"Matrix {name} — after operation (c):", M, n)


# ── Main ──────────────────────────────────────────────────────────────────────

def main() -> None:
    print("=== Car Matrix Operations ZD4 ===")

    while True:
        try:
            n = int(input("\nEnter matrix dimension n (>= 3): "))
            if n >= 3:
                break
            print("  [!] n must be at least 3.")
        except ValueError:
            print("  [!] Enter an integer.")

    X = make_car_matrix(n)
    Y = deepcopy(X)

    process_matrix("X", X, n)
    process_matrix("Y", Y, n)


if __name__ == "__main__":
    main()
