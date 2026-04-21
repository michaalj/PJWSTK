# Z3 - Check whether specific three-base (triplet) segments exist
#       in a long DNA/RNA sequence.

SEQUENCE = "AAAAAGGAATTCCCCTAGAATTAAAAACCAGGTTACTG"
TRIPLETS  = ["AAA", "ATT", "GGG", "AGG"]

print(f"Sequence : {SEQUENCE}")
print(f"Length   : {len(SEQUENCE)}")
print(f"Triplets to search: {TRIPLETS}\n")

print("Search results:")
print("-" * 40)
for triplet in TRIPLETS:
    found = triplet in SEQUENCE
    status = "FOUND" if found else "NOT FOUND"
    print(f"  {triplet}  →  {status}")
