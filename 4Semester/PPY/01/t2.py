# Z2 - Ask the user for name and birth year, then calculate and display age

CURRENT_YEAR = 2026

name = input("Enter your name: ")
birth_year = int(input("Enter your birth year: "))

age = CURRENT_YEAR - birth_year

print(f"Hello, {name}! You are {age} years old.")
