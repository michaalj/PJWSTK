# Z8 - Two n×n matrices of Car records {brand, year, price}.
#       Operations (applied to BOTH matrices via functions):
#
#   a) For each column (except the last element in that column):
#        If a random car's price in the column < price of the LAST car in that column:
#          increase all cars' prices (except the last) in that column
#          by the price of the YOUNGEST car found LEFT of both diagonals.
#
#   b) Print cars whose brand contains neither 'a' nor 'd'
#      AND whose price > price of the OLDEST car on the border.
#
#   c) Reduce the prices of the TWO most expensive cars on both diagonals by 20%.

import random
from dataclasses import dataclass, field
from copy import deepcopy

# ── Car record ────────────────────────────────────────────────────────────────

BRANDS = [
    "Toyota", "BMW", "Ford", "Volvo", "Kio",
    "Nissin", "Fern", "Hino", "Opel", "Rover",
    "Peugeot", "Renult", "Suzuki", "Mitsu", "Hyun",
    "Skod", "Lex", "Infiniti", "Porsch", "Jeep",
]

@dataclass
class Car:
    brand: str
    year:  int
    price: float

    def __str__(self) -> str:
        return f"{self.brand:<12} {self.year}  ${self.price:>10,.2f}"


# ── Matrix factory ────────────────────────────────────────────────────────────

def make_car_matrix(n: int) -> list[list[Car]]:
    return [
        [Car(random.choice(BRANDS), random.randint(2000, 2024), random.uniform(5000, 80000))
         for _ in range(n)]
        for _ in range(n)
    ]


# ── Diagonal helpers ──────────────────────────────────────────────────────────

def is_left_of_both_diagonals(i: int, j: int, n: int) -> bool:
    """True when (i,j) is strictly left of both the main and anti-diagonal."""
    return j < i and j < (n - 1 - i)


def is_on_either_diagonal(i: int, j: int, n: int) -> bool:
    return i == j or i + j == n - 1


def is_border(i: int, j: int, n: int) -> bool:
    return i == 0 or i == n - 1 or j == 0 or j == n - 1


# ── Print helper ──────────────────────────────────────────────────────────────

def print_matrix(title: str, M: list[list[Car]], n: int) -> None:
    print(f"\n{title}")
    for i, row in enumerate(M):
        print(f"  Row {i}: " + "  |  ".join(str(c) for c in row))


# ── Operation a) ──────────────────────────────────────────────────────────────

def operation_a(M: list[list[Car]], n: int) -> None:
    """
    For each column (except last element in column):
      Find youngest car LEFT of both diagonals.
      If a random car's price in col < last car's price in col:
        add youngest car's price to all non-last cars in that column.
    """
    # Youngest car left of both diagonals
    left_cars = [
        M[i][j]
        for i in range(n) for j in range(n)
        if is_left_of_both_diagonals(i, j, n)
    ]

    if not left_cars:
        print("  [op-a] No cars left of both diagonals found.")
        return

    youngest = max(left_cars, key=lambda c: c.year)
    bonus = youngest.price

    for col in range(n):
        last_price = M[n - 1][col].price
        sample_car = random.choice([M[i][col] for i in range(n - 1)])
        if sample_car.price < last_price:
            for row in range(n - 1):           # skip last element
                M[row][col].price += bonus


# ── Operation b) ──────────────────────────────────────────────────────────────

def operation_b(M: list[list[Car]], n: int) -> None:
    """
    Print cars whose brand has neither 'a' nor 'd'
    AND whose price > price of the oldest car on the border.
    """
    border_cars = [
        M[i][j]
        for i in range(n) for j in range(n)
        if is_border(i, j, n)
    ]
    oldest_border = min(border_cars, key=lambda c: c.year)
    threshold = oldest_border.price

    print(f"\n  [op-b] Oldest border car: {oldest_border} → price threshold = ${threshold:,.2f}")
    print(f"  Cars with brand not containing 'a' or 'd' AND price > ${threshold:,.2f}:")

    found = False
    for i in range(n):
        for j in range(n):
            c = M[i][j]
            if 'a' not in c.brand and 'd' not in c.brand and c.price > threshold:
                print(f"    [{i},{j}] {c}")
                found = True
    if not found:
        print("    None found.")


# ── Operation c) ──────────────────────────────────────────────────────────────

def operation_c(M: list[list[Car]], n: int) -> None:
    """Reduce prices of the TWO most expensive diagonal cars by 20%."""
    diag_cells = [
        (i, j)
        for i in range(n) for j in range(n)
        if is_on_either_diagonal(i, j, n)
    ]
    diag_cells_sorted = sorted(diag_cells, key=lambda ij: M[ij[0]][ij[1]].price, reverse=True)
    top2 = diag_cells_sorted[:2]

    print("\n  [op-c] Reducing prices of the 2 most expensive diagonal cars by 20%:")
    for i, j in top2:
        old = M[i][j].price
        M[i][j].price *= 0.80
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
    print("=== Car Matrix Operations (Z8) ===")

    while True:
        try:
            n = int(input("\nEnter matrix dimension n (>= 3): "))
            if n >= 3:
                break
            print("  [!] n must be at least 3.")
        except ValueError:
            print("  [!] Enter an integer.")

    X = make_car_matrix(n)
    Y = deepcopy(X)       # independent copy so both start identically

    # Apply all operations twice — once per matrix
    process_matrix("X", X, n)
    process_matrix("Y", Y, n)


if __name__ == "__main__":
    main()
