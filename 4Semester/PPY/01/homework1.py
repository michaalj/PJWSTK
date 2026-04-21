# ZD1 - Convert Cartesian coordinates (x, y, z) to Spherical and Cylindrical coordinates
#
# Cylindrical: (r, phi, z)
#   r   = sqrt(x^2 + y^2)
#   phi = atan2(y, x)       [radians]
#   z   = z
#
# Spherical: (rho, theta, phi)
#   rho   = sqrt(x^2 + y^2 + z^2)
#   theta = atan2(sqrt(x^2 + y^2), z)   [polar angle from Z axis, radians]
#   phi   = atan2(y, x)                 [azimuthal angle, radians]

import math


def cartesian_to_cylindrical(x: float, y: float, z: float) -> tuple[float, float, float]:
    """
    Convert Cartesian (x, y, z) to Cylindrical (r, phi, z).

    Returns:
        r   - radial distance from Z axis
        phi - azimuthal angle in radians
        z   - height (unchanged)
    """
    r = math.sqrt(x**2 + y**2)
    phi = math.atan2(y, x)
    return r, phi, z


def cartesian_to_spherical(x: float, y: float, z: float) -> tuple[float, float, float]:
    """
    Convert Cartesian (x, y, z) to Spherical (rho, theta, phi).

    Returns:
        rho   - radial distance from origin
        theta - polar angle from Z axis in radians
        phi   - azimuthal angle in radians
    """
    rho = math.sqrt(x**2 + y**2 + z**2)
    theta = math.atan2(math.sqrt(x**2 + y**2), z) if rho != 0 else 0.0
    phi = math.atan2(y, x)
    return rho, theta, phi


def get_float_input(prompt: str) -> float:
    """Safely read a float value from the user."""
    while True:
        try:
            return float(input(prompt))
        except ValueError:
            print("  [!] Invalid input. Please enter a numeric value.")


def main() -> None:
    print("=" * 50)
    print("  Coordinate System Converter")
    print("  Cartesian -> Cylindrical & Spherical")
    print("=" * 50)
    print("Enter Cartesian coordinates of a point in 3D space:\n")

    x = get_float_input("  x = ")
    y = get_float_input("  y = ")
    z = get_float_input("  z = ")

    # --- Cylindrical ---
    r, phi_cyl, z_cyl = cartesian_to_cylindrical(x, y, z)

    # --- Spherical ---
    rho, theta, phi_sph = cartesian_to_spherical(x, y, z)

    # --- Output ---
    print("\n" + "=" * 50)
    print("  INPUT  — Cartesian coordinates")
    print("=" * 50)
    print(f"  x = {x}")
    print(f"  y = {y}")
    print(f"  z = {z}")

    print("\n" + "=" * 50)
    print("  OUTPUT — Cylindrical coordinates (r, φ, z)")
    print("=" * 50)
    print(f"  r   = {r:.6f}")
    print(f"  φ   = {phi_cyl:.6f} rad  ({math.degrees(phi_cyl):.4f}°)")
    print(f"  z   = {z_cyl:.6f}")

    print("\n" + "=" * 50)
    print("  OUTPUT — Spherical coordinates (ρ, θ, φ)")
    print("=" * 50)
    print(f"  ρ   = {rho:.6f}")
    print(f"  θ   = {theta:.6f} rad  ({math.degrees(theta):.4f}°)")
    print(f"  φ   = {phi_sph:.6f} rad  ({math.degrees(phi_sph):.4f}°)")
    print("=" * 50)


if __name__ == "__main__":
    main()
