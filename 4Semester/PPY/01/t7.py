# Z7 - Ask user for two numbers a and b, then display: sum, difference,
#       product, quotient, sqrt(a+b), a^b and b^a

import math

a = float(input("Enter number a: "))
b = float(input("Enter number b: "))

print(f"\nResults for a = {a} and b = {b}:")
print(f"  Sum          (a + b)   = {a + b}")
print(f"  Difference   (a - b)   = {a - b}")
print(f"  Product      (a * b)   = {a * b}")

if b != 0:
    print(f"  Quotient     (a / b)   = {a / b}")
else:
    print("  Quotient     (a / b)   = undefined (division by zero)")

if (a + b) >= 0:
    print(f"  Square root  √(a + b)  = {math.sqrt(a + b):.6f}")
else:
    print("  Square root  √(a + b)  = undefined (negative value under root)")

print(f"  Power        a^b       = {a ** b}")
print(f"  Power        b^a       = {b ** a}")
