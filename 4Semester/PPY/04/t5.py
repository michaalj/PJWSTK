# Z5 - Prime factorization of natural number N.
#       Algorithm: trial division starting from k=2, track multiplicity of each factor.

def prime_factorization(n: int) -> dict[int, int]:
    """
    Return the prime factorization of n as {prime: exponent}.
    Prints each division step as shown in the task description.
    """
    if n <= 1:
        return {}

    factors: dict[int, int] = {}
    original = n
    k = 2

    while n > 1:
        if n % k == 0:
            print(f"{'*' * 14}")
            print(f"k = {k}")
            exponent = 0
            while n % k == 0:
                quotient  = n // k
                remainder = n % k
                print(f"  {n}/{k} = {quotient}  r {remainder}")
                n //= k
                exponent += 1
            factors[k] = exponent
            print(f"  k={k}  n_{k}={exponent}")
        k += 1

    return factors


def format_factorization(n: int, factors: dict[int, int]) -> str:
    """Format the result as e.g. '180 = 2^2 * 3^2 * 5^1'"""
    parts = [f"{base}^{exp}" for base, exp in factors.items()]
    return f"{n} = " + " * ".join(parts)


def get_natural_number() -> int:
    while True:
        try:
            n = int(input("Enter a natural number N (>= 2): "))
            if n >= 2:
                return n
            print("  [!] N must be >= 2.")
        except ValueError:
            print("  [!] Invalid input.")


def main() -> None:
    print("=== Prime Factorization ===\n")
    N = get_natural_number()
    original = N

    print(f"\nFactorizing N = {N}:\n")
    factors = prime_factorization(N)
    print(f"{'*' * 14}")

    print(f"\nResult: {format_factorization(original, factors)}")


if __name__ == "__main__":
    main()
