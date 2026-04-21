# Z1 - Generate a list of 1000 random natural numbers from [1, 100].
#       Create a second list containing numbers divisible by 7 but NOT by 5.
#       Print the second list.

import random

numbers = [random.randint(1, 100) for _ in range(1000)]

filtered = [n for n in numbers if n % 7 == 0 and n % 5 != 0]

print("Numbers divisible by 7 but NOT by 5:")
print(filtered)
print(f"\nCount: {len(filtered)} out of 1000")
