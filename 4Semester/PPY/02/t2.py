# Z2 - Read three numbers, then print the largest and the smallest

a = float(input("Enter first number:  "))
b = float(input("Enter second number: "))
c = float(input("Enter third number:  "))

largest  = max(a, b, c)
smallest = min(a, b, c)

print(f"\nLargest  value: {largest}")
print(f"Smallest value: {smallest}")
