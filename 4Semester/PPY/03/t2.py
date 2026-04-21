# Z2 - Find all Pythagorean triples in range [1, N] using a list comprehension.
#       N = 30. Triples are stored as tuples (a, b, c) where a <= b <= c.

N = 30

triples = [
    (a, b, c)
    for a in range(1, N + 1)
    for b in range(a, N + 1)
    for c in range(b, N + 1)
    if a**2 + b**2 == c**2
]

print(f"Pythagorean triples in range [1, {N}]:\n")
for triple in triples:
    a, b, c = triple
    print(f"  {triple}   →  {a}² + {b}² = {c}²  ({a**2} + {b**2} = {c**2})")

print(f"\nTotal: {len(triples)} triple(s) found.")
