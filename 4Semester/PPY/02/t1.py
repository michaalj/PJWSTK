# Z1 - Generate 5 pseudorandom numbers from the range 1 to 100

import random

print("5 pseudorandom numbers from range [1, 100]:")
for i in range(1, 6):
    number = random.randint(1, 100)
    print(f"  [{i}] {number}")
