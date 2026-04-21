# Exercise 2 – OOP Container Management System

**Topic:** Object-Oriented Programming — inheritance, interfaces, exceptions

## Description

A console application simulating a container ship management system. Ships can carry different types of containers, each with specific loading rules and safety behaviors.

## Project Structure

```
2/
├── Ship.cs                        # Ship class managing a container fleet
├── Program.cs                     # Entry point with demo scenarios
├── Containers/
│   ├── Container.cs               # Abstract base class
│   ├── RefrigeratedContainer.cs   # Temperature-controlled cargo
│   ├── GasContainer.cs            # Pressurized gas cargo
│   └── LiquidContainer.cs         # Liquid cargo (hazardous/safe)
├── Interfaces/
│   └── IHazardNotifier.cs         # Interface for dangerous cargo alerts
└── Exceptions/
    └── OverfillException.cs       # Thrown when container capacity is exceeded
```

## Key Concepts

- **Inheritance:** All container types extend the abstract `Container` class
- **Interfaces:** `GasContainer` and `LiquidContainer` implement `IHazardNotifier`
- **Custom exceptions:** `OverfillException` for capacity violations
- **Collections:** Ships maintain a list of containers with weight constraints

## Business Rules

| Container Type | Load Limit |
|---|---|
| Refrigerated | 100% of max capacity |
| Gas | 100% of max capacity (hazard notification on overflow) |
| Liquid (safe) | 90% of max capacity |
| Liquid (hazardous) | 50% of max capacity |

- Ships enforce a maximum total container weight
- Containers can be transferred between ships (rollback on failure)

## How to Run

```bash
dotnet run --project APBD2.csproj
```
