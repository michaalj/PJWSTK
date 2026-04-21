# Z10 - Count how many times each character appears in a user-supplied string.
#        Print occurrences sorted from the character with the fewest appearances
#        to the one with the most (ascending by count, then alphabetically).

def count_characters(text: str) -> dict[str, int]:
    """Return a dict mapping each character to its occurrence count."""
    counts: dict[str, int] = {}
    for char in text:
        counts[char] = counts.get(char, 0) + 1
    return counts


def main() -> None:
    text = input("Enter a sequence of characters: ")

    if not text:
        print("Empty input — nothing to count.")
        return

    counts = count_characters(text)

    # Sort: primary key = count (ascending), secondary key = character (alphabetical)
    sorted_items = sorted(counts.items(), key=lambda item: (item[1], item[0]))

    print(f"\nCharacter frequencies (sorted ascending by count):\n")
    print(f"  {'Char':>6}  {'Count':>6}  {'Bar'}")
    print("  " + "-" * 40)
    for char, count in sorted_items:
        display = repr(char) if char == ' ' else char
        bar = "█" * count
        print(f"  {display:>6}  {count:>6}  {bar}")

    print(f"\nTotal unique characters: {len(counts)}")
    print(f"Total characters       : {len(text)}")


if __name__ == "__main__":
    main()
