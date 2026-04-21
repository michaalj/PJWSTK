# Z4 - Function that accepts a list, tuple or any sequence and returns:
#         (min_index, min_value, max_index, max_value)
#       Tested on a randomly generated list of integers.

import random
from typing import Any, Sequence


def min_max_info(seq: Sequence[Any]) -> tuple:
    """
    Find the index and value of the minimum and maximum elements.

    Args:
        seq: Any sequence (list, tuple, str of comparables, etc.)

    Returns:
        (min_index, min_value, max_index, max_value)

    Raises:
        ValueError: if the sequence is empty.
    """
    if not seq:
        raise ValueError("Sequence must not be empty.")

    min_idx = max_idx = 0

    for i in range(1, len(seq)):
        if seq[i] < seq[min_idx]:
            min_idx = i
        if seq[i] > seq[max_idx]:
            max_idx = i

    return min_idx, seq[min_idx], max_idx, seq[max_idx]


def main() -> None:
    print("=== Min / Max Index & Value Finder ===\n")

    # --- Test on a randomly generated list ---
    size = 15
    data: list[int] = [random.randint(-50, 50) for _ in range(size)]

    print(f"Random list ({size} elements):")
    print(f"  {data}\n")

    min_i, min_v, max_i, max_v = min_max_info(data)

    print(f"  Minimum: value = {min_v:>4}  at index {min_i}")
    print(f"  Maximum: value = {max_v:>4}  at index {max_i}")

    # --- Test on a tuple ---
    sample_tuple = (3, 1, 4, 1, 5, 9, 2, 6, 5, 3)
    print(f"\nTest on tuple: {sample_tuple}")
    mi, mv, xi, xv = min_max_info(sample_tuple)
    print(f"  Minimum: value = {mv}  at index {mi}")
    print(f"  Maximum: value = {xv}  at index {xi}")

    # --- Verify against built-ins ---
    print(f"\nVerification (built-ins):")
    print(f"  min() = {min(data)} at index {data.index(min(data))}  "
          f"{'✔' if min_v == min(data) else '✘'}")
    print(f"  max() = {max(data)} at index {data.index(max(data))}  "
          f"{'✔' if max_v == max(data) else '✘'}")


if __name__ == "__main__":
    main()
