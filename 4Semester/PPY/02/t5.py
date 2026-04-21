# Z5 - Display a multiplication table for numbers 1 to 100 using nested for loops
#
# Note: printing a full 100×100 grid would produce 10 000 lines and be unreadable.
# The table is printed in a clean, aligned format. For large ranges a header row
# is included every 20 rows so the output remains navigable.

LIMIT = 100
COL_WIDTH = 6  # characters per cell

# --- Header ---
header = " " * COL_WIDTH + "".join(f"{j:>{COL_WIDTH}}" for j in range(1, LIMIT + 1))
separator = "-" * len(header)

print("Multiplication table (1 to 100)\n")
print(header)
print(separator)

for i in range(1, LIMIT + 1):
    row = f"{i:>{COL_WIDTH}}" + "".join(f"{i * j:>{COL_WIDTH}}" for j in range(1, LIMIT + 1))
    print(row)

    # Reprint header every 20 rows for readability
    if i % 20 == 0 and i < LIMIT:
        print(separator)
        print(header)
        print(separator)
