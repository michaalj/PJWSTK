# Z7 - Find products that were bought together in transactions.
#       Uses sets for unique products per transaction and nested list comprehensions
#       to generate all pairs within each transaction.

from itertools import combinations

transactions = [
    ["milk", "bread", "eggs"],
    ["bread", "butter"],
    ["milk", "eggs", "cheese"],
    ["bread", "cheese", "yogurt"],
    ["bread", "milk", "cheese"],
    ["bread", "milk", "yogurt"],
    ["bread", "milk", "eggs"],
]

# --- Count co-occurrences of every pair using a dict ---
pair_counts: dict[tuple, int] = {}

for transaction in transactions:
    # Use a set to ensure unique products per transaction
    unique_products = set(transaction)
    # Generate all 2-element combinations (pairs) within this transaction
    for pair in combinations(sorted(unique_products), 2):
        pair_counts[pair] = pair_counts.get(pair, 0) + 1

# --- Filter pairs that appear more than once and sort by count descending ---
frequent_pairs = {
    pair: count
    for pair, count in pair_counts.items()
    if count > 1
}
sorted_pairs = sorted(frequent_pairs.items(), key=lambda x: (-x[1], x[0]))

# --- Output ---
print("=== Products Bought Together ===\n")
print(f"Total transactions analysed: {len(transactions)}")
print(f"Unique product pairs found : {len(pair_counts)}")
print(f"Pairs with 2+ co-purchases : {len(frequent_pairs)}\n")

print("Products bought together (2 or more times):")
print("-" * 50)
for pair, count in sorted_pairs:
    occurrence = "occurrence" if count == 1 else "occurrences"
    print(f"  {str(pair):<35} {count} {occurrence}")

print("\nAll pair counts (including single occurrences):")
print("-" * 50)
for pair, count in sorted(pair_counts.items(), key=lambda x: (-x[1], x[0])):
    print(f"  {str(pair):<35} {count}")
