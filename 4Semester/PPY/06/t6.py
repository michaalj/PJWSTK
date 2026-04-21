# Z6 - Read scalars a, b, c and an n×n matrix from the keyboard.
#       Print: a+b, a+b+c, a*b, a*b+c, a*b*c, ...
#       The pattern extends element-wise using the matrix values.

def get_int(prompt: str) -> int:
    while True:
        try:
            return int(input(prompt))
        except ValueError:
            print("  [!] Enter an integer.")


def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Enter a number.")


def read_matrix(n: int, name: str) -> list[list[float]]:
    print(f"\nEnter {n}×{n} matrix {name} (row by row):")
    M = []
    for i in range(n):
        row = []
        for j in range(n):
            row.append(get_float(f"  {name}[{i}][{j}] = "))
        M.append(row)
    return M


def main() -> None:
    print("=== Scalar & Matrix Expression Printer (Z6) ===\n")

    a = get_float("Enter scalar a: ")
    b = get_float("Enter scalar b: ")
    c = get_float("Enter scalar c: ")

    n = get_int("Enter matrix dimension n: ")
    matrix = read_matrix(n, "m")

    # --- Scalar expressions ---
    print("\n--- Scalar expressions ---")
    print(f"  a + b          = {a + b}")
    print(f"  a + b + c      = {a + b + c}")
    print(f"  a * b          = {a * b}")
    print(f"  a * b + c      = {a * b + c}")
    print(f"  a * b * c      = {a * b * c}")

    # --- Element-wise matrix expressions ---
    print("\n--- Element-wise matrix expressions (for each matrix element m[i][j]) ---")

    ops = [
        ("a + b + m[i][j]",     lambda m: a + b + m),
        ("a + b + c + m[i][j]", lambda m: a + b + c + m),
        ("a * b * m[i][j]",     lambda m: a * b * m),
        ("a * b + c + m[i][j]", lambda m: a * b + c + m),
        ("a * b * c * m[i][j]", lambda m: a * b * c * m),
    ]

    for label, fn in ops:
        print(f"\n  Expression: {label}")
        for row in matrix:
            print("    " + "  ".join(f"{fn(v):10.3f}" for v in row))


if __name__ == "__main__":
    main()
