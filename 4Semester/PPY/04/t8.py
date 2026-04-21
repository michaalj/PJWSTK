# Z8 - Analyse blood type data: count occurrences per type and Rh+/Rh-.
#       Uses sets for all unique blood types and dicts for counts.

blood_types_data = ["A+", "AB-", "B+", "0+", "A+", "AB+", "B-", "0+", "A-"]

# All possible blood types (standard ABO + Rh system)
ALL_TYPES = {"A+", "A-", "B+", "B-", "AB+", "AB-", "0+", "0-"}

# --- Count each blood type ---
type_counts: dict[str, int] = {bt: 0 for bt in ALL_TYPES}
for bt in blood_types_data:
    if bt in type_counts:
        type_counts[bt] += 1

# --- Count Rh+ and Rh- ---
rh_positive = sum(1 for bt in blood_types_data if bt.endswith("+"))
rh_negative = sum(1 for bt in blood_types_data if bt.endswith("-"))

# --- Output ---
print("=== Blood Type Analysis ===\n")
print(f"Total patients: {len(blood_types_data)}\n")

print("Blood type distribution:")
print("-" * 35)

# Sort: alphabetically by blood group name for readability
for bt in sorted(type_counts.keys()):
    count = type_counts[bt]
    bar = "█" * count if count > 0 else "-"
    print(f"  {bt:<6} : {count:>3} patient(s)  {bar}")

print()
print("Rh factor distribution:")
print("-" * 35)
print(f"  Rh+  : {rh_positive} patient(s)")
print(f"  Rh-  : {rh_negative} patient(s)")

print()
print("Summary:")
most_common = max(type_counts, key=type_counts.get)
print(f"  Most common blood type : {most_common} ({type_counts[most_common]} patient(s))")
rh_dominant = "Rh+" if rh_positive >= rh_negative else "Rh-"
print(f"  Dominant Rh factor     : {rh_dominant}")
