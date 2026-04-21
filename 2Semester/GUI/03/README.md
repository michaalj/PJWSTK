# GUI — Lab 03: Interface Segregation, Exceptions, and Sorting

Explores advanced structural patterns: object comparison and sorting, constructor-level validation via custom exceptions, and the Interface Segregation Principle.

## Demonstrated Concepts

### `geometry` package
- **Constants in Interfaces:** `Figure` defines an implicit `public static final MAX` bound.
- **Constructor Validation:** `Square` throws `TooBigSquareException` immediately if the side length exceeds `MAX`.
- **`Comparable<T>`:** `Square` implements natural ordering by area, enabling `Arrays.sort()` to work autonomously.

### `devices` package
- **Abstract Base Class:** `ElectronicDevice` holds shared state (`producer`, `price`).
- **Interface Segregation:** Capabilities are split into `Callable`, `Textable`, `Surfable`, and `Playable` — each device implements only what it supports.
- **Anonymous Comparator:** Devices are sorted by price using an anonymous `Comparator<ElectronicDevice>` inside `Arrays.sort()`.

## Set Up and Run

```bash
cd 03/Main
javac -d bin src/Main.java src/geometry/*.java src/devices/*.java
java -cp bin Main
```

## Structure

```
03/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       ├── devices/
│       │   ├── Callable.java
│       │   ├── ElectronicDevice.java
│       │   ├── GameConsole.java
│       │   ├── LandlinePhone.java
│       │   ├── MobilePhone.java
│       │   ├── Playable.java
│       │   ├── Smartphone.java
│       │   ├── Surfable.java
│       │   └── Textable.java
│       └── geometry/
│           ├── Figure.java
│           ├── Square.java
│           └── TooBigSquareException.java
└── README.md
```
