# Z2 - Convert a natural number N to its binary representation.
#       Algorithm: repeatedly divide N by 2, collect remainders, reverse.

def to_binary(n: int) -> str:
    """Convert a non-negative integer to its binary string using the remainder method."""
    if n == 0:
        return "0"

    remainders = []
    original = n

    print(f"\nConversion steps for N = {n}:")
    print("-" * 30)

    while n > 0:
        remainder = n % 2
        quotient  = n // 2
        print(f"  {n} // 2 = {quotient}  remainder {remainder}")
        remainders.append(remainder)
        n = quotient

    print(f"\nRemainders collected (last to first): {remainders}")
    binary_digits = remainders[::-1]
    binary_str = "".join(str(d) for d in binary_digits)

    print(f"Reversed (binary representation)  : {binary_str}")
    return binary_str


def get_natural_number() -> int:
    while True:
        try:
            n = int(input("Enter a natural number N (>= 0): "))
            if n >= 0:
                return n
            print("  [!] N must be >= 0.")
        except ValueError:
            print("  [!] Invalid input. Enter an integer.")


def main() -> None:
    print("=== Natural Number to Binary Converter ===")
    N = get_natural_number()
    binary = to_binary(N)
    print(f"\nResult: {N} in binary = {binary}")
    print(f"Verification (Python built-in bin()): {bin(N)}")


if __name__ == "__main__":
    main()
