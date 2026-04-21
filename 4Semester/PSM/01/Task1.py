import math

def normalize_angle_radians(x):
    x = x % (2 * math.pi)
    if 0 <= x < math.pi / 2:
        return x
    elif math.pi / 2 <= x < math.pi:
        return math.pi - x
    elif math.pi <= x < 3 * math.pi / 2:
        return (x - math.pi) * (-1)
    else:
        return (2 * math.pi - x) * (-1)

def normalize_angle_degrees(x):
    x = x % 360
    if 0 <= x < 90:
        return math.radians(x)
    elif 90 <= x < 180:
        return math.radians(180 - x)
    elif 180 <= x < 270:
        return math.radians(x - 180) * (-1)
    else:
        return math.radians(360 - x) * (-1)

def compute_sin_terms(x, is_degrees):
    if is_degrees:
        x = normalize_angle_degrees(x)
    else:
        x = normalize_angle_radians(x)

    results = []
    total = x
    exponent = 3
    sign_term = -1.0
    results.append(total)

    for _ in range(1, 10):
        total += sign_term * (math.pow(x, exponent) / math.factorial(exponent))
        exponent += 2
        sign_term *= -1
        results.append(total)

    return results

print("Select input mode:")
print("-> q: angle in degrees\n-> a: angle in radians")
choice = input("Your choice: ")

if choice.lower() == "q":
    angle = float(input("Enter angle in degrees: "))
    lib_val = math.sin(math.radians(angle))
    results = compute_sin_terms(angle, True)
    print(f"\n{'Terms':<8} {'Taylor sin':<22} {'Library sin':<22} {'|Difference|'}")
    for i, val in enumerate(results, 1):
        print(f"{i:<8} {val:<22.10f} {lib_val:<22.10f} {math.fabs(val - lib_val):.10f}")

elif choice.lower() == "a":
    angle = float(input("Enter angle in radians: "))
    lib_val = math.sin(angle)
    results = compute_sin_terms(angle, False)
    print(f"\n{'Terms':<8} {'Taylor sin':<22} {'Library sin':<22} {'|Difference|'}")
    for i, val in enumerate(results, 1):
        print(f"{i:<8} {val:<22.10f} {lib_val:<22.10f} {math.fabs(val - lib_val):.10f}")

else:
    print("Invalid option entered.")
