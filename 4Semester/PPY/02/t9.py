# Z9 - Generate all Catalan numbers less than 1 000 000.
#       Report how many are even and how many are odd.
#
# Recurrence:
#   C0       = 1
#   C(n+1)   = (4n + 2) / (n + 2) * Cn

LIMIT = 1_000_000

catalan_numbers = []
c = 1   # C0
n = 0

while c < LIMIT:
    catalan_numbers.append(c)
    c = (4 * n + 2) * c // (n + 2)
    n += 1

even_count = sum(1 for c in catalan_numbers if c % 2 == 0)
odd_count  = len(catalan_numbers) - even_count

print(f"Catalan numbers less than {LIMIT:,}:\n")
for idx, c in enumerate(catalan_numbers):
    parity = "even" if c % 2 == 0 else "odd"
    print(f"  C{idx:<3} = {c:>10,}  ({parity})")

print(f"\nTotal count : {len(catalan_numbers)}")
print(f"Even numbers: {even_count}")
print(f"Odd numbers : {odd_count}")
