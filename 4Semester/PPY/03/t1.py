# Z1 - Generate a list of 20 pseudorandom numbers from range <-10, 20>,
#       compute the sum, then swap the largest and smallest values.

import random

numbers = [random.randint(-10, 20) for _ in range(20)]

print("Original list:")
print(numbers)

total = sum(numbers)
print(f"\nSum of all elements: {total}")

min_val = min(numbers)
max_val = max(numbers)
min_idx = numbers.index(min_val)
max_idx = numbers.index(max_val)

numbers[min_idx], numbers[max_idx] = numbers[max_idx], numbers[min_idx]

print(f"\nSwapped: max ({max_val} at index {max_idx}) <-> min ({min_val} at index {min_idx})")
print("List after swap:")
print(numbers)
