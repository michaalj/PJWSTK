# Z7 - Sequence: a0 = 1, a1 = 2, an = 3*a(n-1) + a(n-2)
#       Find and print the smallest term greater than the user-supplied value k.

def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Invalid input. Enter a numeric value.")


def main() -> None:
    k = get_float("Enter value k: ")

    a_prev2 = 1   # a0
    a_prev1 = 2   # a1

    # Check if a0 or a1 already exceed k
    if a_prev2 > k:
        print(f"\nSmallest term greater than {k}: a0 = {a_prev2}")
        return
    if a_prev1 > k:
        print(f"\nSmallest term greater than {k}: a1 = {a_prev1}")
        return

    n = 2
    while True:
        a_n = 3 * a_prev1 + a_prev2
        if a_n > k:
            print(f"\nSmallest term greater than {k}: a{n} = {a_n}")
            break
        a_prev2 = a_prev1
        a_prev1 = a_n
        n += 1


if __name__ == "__main__":
    main()
