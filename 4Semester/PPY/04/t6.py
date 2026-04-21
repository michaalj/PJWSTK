# Z6 - Identify the most popular tags on a social platform.
#       Input: list of lists of tags (one inner list per post).
#       Uses sets for unique tags and dicts for counting occurrences.

posts = [
    ["python", "programming", "algorithms"],
    ["data science", "python", "data analysis"],
    ["python", "machine learning"],
    ["algorithms", "programming", "data structures"],
    ["machine learning", "data science", "python"],
    ["programming", "python", "web development"],
    ["data science", "machine learning", "algorithms"],
    ["python", "data analysis", "visualization"],
    ["web development", "programming", "javascript"],
    ["algorithms", "data structures", "python"],
]

# --- All unique tags ---
unique_tags: set[str] = {tag for post in posts for tag in post}

# --- Count occurrences using a dict ---
tag_counts: dict[str, int] = {tag: 0 for tag in unique_tags}
for post in posts:
    for tag in post:
        tag_counts[tag] += 1

# --- Sort by count descending, then alphabetically ---
sorted_tags = sorted(tag_counts.items(), key=lambda x: (-x[1], x[0]))

# --- Output ---
print("=== Social Platform Tag Analysis ===\n")
print(f"Total posts       : {len(posts)}")
print(f"Unique tags found : {len(unique_tags)}\n")

print("Tag frequency (most popular first):")
print("-" * 40)
for tag, count in sorted_tags:
    bar = "█" * count
    print(f"  {tag:<25} {count:>3}  {bar}")

print("\nTop 3 most popular tags:")
for i, (tag, count) in enumerate(sorted_tags[:3], 1):
    print(f"  {i}. '{tag}' — {count} post(s)")
