# Z9 - Analyse hospital patient data: diagnoses, medications, and admission dates.
#       Output:
#         - Most frequent diagnoses (sorted descending)
#         - Most frequently prescribed medications (sorted descending)
#         - Days with the most distinct medications prescribed

patients = {
    "2024-03-01": {
        "diagnoses": ["pneumonia", "fever"],
        "medications": ["antibiotic", "antipyretic drugs"]
    },
    "2024-03-02": {
        "diagnoses": ["broken leg"],
        "medications": ["cast"]
    },
    "2024-03-03": {
        "diagnoses": ["flu", "sore throat"],
        "medications": ["flu medication", "throat lozenges"]
    },
    "2024-03-04": {
        "diagnoses": ["pneumonia", "pneumonia", "pneumonia", "flu"],
        "medications": ["antibiotic", "antibiotic", "antipyretic drugs", "antibiotic"]
    },
    "2024-03-05": {
        "diagnoses": ["stomach ache"],
        "medications": ["stomach pain reliever"]
    },
}

# --- Count diagnoses ---
diagnosis_counts: dict[str, int] = {}
for day_data in patients.values():
    for diagnosis in day_data["diagnoses"]:
        diagnosis_counts[diagnosis] = diagnosis_counts.get(diagnosis, 0) + 1

# --- Count medications ---
medication_counts: dict[str, int] = {}
for day_data in patients.values():
    for med in day_data["medications"]:
        medication_counts[med] = medication_counts.get(med, 0) + 1

# --- Count UNIQUE medications per day ---
unique_meds_per_day: dict[str, int] = {
    date: len(set(day_data["medications"]))
    for date, day_data in patients.items()
}

max_unique = max(unique_meds_per_day.values())
days_with_most = {
    date: count
    for date, count in unique_meds_per_day.items()
    if count == max_unique
}

# --- Sorted results ---
sorted_diagnoses  = sorted(diagnosis_counts.items(),  key=lambda x: (-x[1], x[0]))
sorted_medications = sorted(medication_counts.items(), key=lambda x: (-x[1], x[0]))

# --- Output ---
print("=== Hospital Patient Data Analysis ===\n")

print("Most frequent diagnoses:")
print("-" * 45)
for diagnosis, count in sorted_diagnoses:
    occurrence = "occurrence" if count == 1 else "occurrences"
    print(f"  - {diagnosis:<30} {count} {occurrence}")

print()
print("Most frequently prescribed medications:")
print("-" * 45)
for med, count in sorted_medications:
    label = "prescription" if count == 1 else "prescriptions"
    print(f"  - {med:<30} {count} {label}")

print()
print(f"Days with the most distinct medications prescribed ({max_unique} unique medication(s)):")
print("-" * 55)
for date, count in sorted(days_with_most.items()):
    meds = set(patients[date]["medications"])
    print(f"  - {date}: {count} unique medication(s) → {sorted(meds)}")

print()
print("Unique medications per day (all days):")
print("-" * 45)
for date, count in sorted(unique_meds_per_day.items()):
    print(f"  {date} : {count} unique medication(s)")
