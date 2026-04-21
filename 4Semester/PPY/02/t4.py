# Z4 - Using a while loop, compute y = 3x for x increasing from 0 to 10

print(f"{'x':>4}  {'y = 3x':>8}")
print("-" * 16)

x = 0
while x <= 10:
    y = 3 * x
    print(f"{x:>4}  {y:>8}")
    x += 1
