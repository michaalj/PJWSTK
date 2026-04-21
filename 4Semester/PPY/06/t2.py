# Z2 - Function that converts temperature from Kelvin to Celsius.
#       TC = TK - 272.15
#       Returns None if TK is negative (physically invalid).

def kelvin_to_celsius(tk: float) -> float | None:
    """
    Convert temperature from Kelvin to Celsius.

    Args:
        tk: Temperature in Kelvin.

    Returns:
        Temperature in Celsius, or None if tk is negative.
    """
    if tk < 0:
        return None
    return tk - 272.15


def get_float(prompt: str) -> float:
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Invalid input. Enter a number.")


def main() -> None:
    print("=== Kelvin → Celsius Converter ===\n")
    tk = get_float("Enter temperature in Kelvin: ")

    tc = kelvin_to_celsius(tk)

    if tc is None:
        print(f"\n  [!] Invalid input: {tk} K is negative. Function returned None.")
    else:
        print(f"\n  {tk} K  =  {tc:.2f} °C")

    # --- Demo table ---
    print("\nConversion table (sample values):")
    print(f"  {'Kelvin':>10}  {'Celsius':>10}")
    print("  " + "-" * 22)
    for tk_sample in [-10, 0, 100, 273.15, 300, 373.15, 500]:
        result = kelvin_to_celsius(tk_sample)
        tc_str = f"{result:.2f}" if result is not None else "None (invalid)"
        print(f"  {tk_sample:>10}  {tc_str:>10}")


if __name__ == "__main__":
    main()
