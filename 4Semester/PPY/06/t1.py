# Z1 - Define four functions: addition, subtraction, multiplication, division.
#       Read a and b from keyboard. b must not be zero.

def add(a: float, b: float) -> float:
    """Return the sum of a and b."""
    return a + b

def subtract(a: float, b: float) -> float:
    """Return the difference of a and b."""
    return a - b

def multiply(a: float, b: float) -> float:
    """Return the product of a and b."""
    return a * b

def divide(a: float, b: float) -> float | None:
    """Return the quotient of a divided by b. Returns None if b == 0."""
    if b == 0:
        print("  [!] Division by zero is undefined.")
        return None
    return a / b


def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Invalid input. Enter a number.")


def get_nonzero_float(prompt: str) -> float:
    while True:
        value = get_float(prompt)
        if value != 0:
            return value
        print("  [!] b must not be zero. Try again.")


def main() -> None:
    print("=== Arithmetic Functions ===\n")
    a = get_float("Enter a: ")
    b = get_nonzero_float("Enter b (must be non-zero): ")

    print(f"\nResults for a = {a}, b = {b}:")
    print(f"  Addition       : {a} + {b} = {add(a, b)}")
    print(f"  Subtraction    : {a} - {b} = {subtract(a, b)}")
    print(f"  Multiplication : {a} * {b} = {multiply(a, b)}")
    print(f"  Division       : {a} / {b} = {divide(a, b)}")


if __name__ == "__main__":
    main()
