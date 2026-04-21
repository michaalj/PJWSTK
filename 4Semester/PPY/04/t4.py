# Z4 - Extended version of Z3: find triplet segments in a sequence
#       and print ALL positions where each triplet occurs.

SEQUENCE = "AAAAAGGAATTCCCCTAGAATTAAAAACCAGGTTACTG"
TRIPLETS  = ["AAA", "ATT", "GGG", "AGG"]

def find_all_positions(sequence: str, triplet: str) -> list[int]:
    """Return all starting indices where `triplet` appears in `sequence`."""
    positions = []
    start = 0
    while True:
        idx = sequence.find(triplet, start)
        if idx == -1:
            break
        positions.append(idx)
        start = idx + 1          # allow overlapping matches
    return positions


print(f"Sequence : {SEQUENCE}")
print(f"Length   : {len(SEQUENCE)}")
print(f"Triplets : {TRIPLETS}\n")

print("Search results (with positions):")
print("=" * 50)

for triplet in TRIPLETS:
    positions = find_all_positions(SEQUENCE, triplet)
    if positions:
        pos_str = ", ".join(str(p) for p in positions)
        print(f"  {triplet}  →  FOUND at position(s): {pos_str}")
        for pos in positions:
            # Highlight the match inside the sequence
            highlighted = (
                SEQUENCE[:pos]
                + f"[{SEQUENCE[pos:pos+len(triplet)]}]"
                + SEQUENCE[pos+len(triplet):]
            )
            print(f"           position {pos:2d}: {highlighted}")
    else:
        print(f"  {triplet}  →  NOT FOUND")
    print()
