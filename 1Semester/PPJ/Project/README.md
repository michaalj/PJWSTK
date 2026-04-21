# Java Final Project: OOP Simulation and State Management

This repository contains the culminating project for the first semester, demonstrating advanced Object-Oriented Programming (OOP) architectures in Java. It is divided into two distinct sub-systems: a combat simulation and a university management system.

All classes are cleanly separated into domain-specific packages (`monsters`, `university`).

## System 1: Monster Arena & Tournament Simulation

Located in the `monsters` package, this module simulates entity combat.
* **State Management:** The `Monster` class dynamically tracks `health` vs `maxHealth` to allow healing between tournament rounds.
* **Combat Engine:** A static `arena(Monster m1, Monster m2)` method processes simultaneous turn-based damage exchange.
* **Tournament Generator:** Dynamically creates 12 random instances of Monsters and executes a complete Round Robin tournament (where every monster fights every other monster).
* **Algorithmic Sorting:** Sorts the objects descending by their total wins using a custom-implemented Bubble Sort on object properties.

## System 2: University Infrastructure Management

Located in the `university` package, this module explores Object Composition and Aggregation.
* **Auto-Incrementing Identities:** The `Student` class utilizes a `private static int idCounter` to automatically generate unique, incrementing IDs for every instantiated student without requiring constructor parameters.
* **Dynamic Array Expansion:** The `University` class leverages a `static addRoom()` method to mathematically resize the `Room[]` array and register new rooms.
* **Waterfall State Filling:** The `addStudent()` method loops through available rooms and cascades the student into the first `Room` that has an available capacity slot.
* **Extra Challenges Implemented:** * `Student` includes `gpa` tracking with constraint-based setters.
  * `Room` includes `hasProjector` hardware toggles.
  * `University` includes an `address` string field for enhanced metadata.

## Structure

```text
Project/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       ├── monsters/
│       │   └── Monster.java
│       └── university/
│           ├── Room.java
│           ├── Student.java
│           └── University.java
└── README.md