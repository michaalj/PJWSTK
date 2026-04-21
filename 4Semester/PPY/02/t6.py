# Z6 - Find all numbers in range [1000, 9999] such that:
#       the number equals the sum of squares of its two 2-digit halves.
#
# Example: 1233 = 12² + 33²  (12² = 144, 33² = 1089, 144 + 1089 = 1233)

results = []

for n in range(1000, 10000):
    left  = n // 100        # first two digits
    right = n % 100         # last two digits
    if left**2 + right**2 == n:
        results.append(n)

print("Numbers in [1000, 9999] where N = (first_half)² + (second_half)²:\n")

if results:
    for n in results:
        left  = n // 100
        right = n % 100
        print(f"  {n}  =  {left}² + {right}²  =  {left**2} + {right**2}")
    print(f"\nTotal count: {len(results)}")
else:
    print("  No such numbers found.")
