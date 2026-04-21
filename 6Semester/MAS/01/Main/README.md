# MAS-01: Class Extent and Serialization

## Topic
Implementation of a **class extent** — a static collection that tracks all instances of a class at runtime — with binary serialization support.

## UML Diagram
![Assignment diagram](../Zadanie - Mas-01 (1).png)

## Domain
Football player management system.

## Key Concepts
| Concept | Implementation |
|---|---|
| Class extent | `static List<Player> players` tracks every created instance |
| Optional attribute | `marketValue` is `Double` (nullable) — player may not have a known value |
| Multi-valued attribute | `Set<String> clubs` — player can belong to multiple clubs |
| Serialization | `ObjectInputStream` / `ObjectOutputStream` persists the extent to `players.bin` |

## Classes
- **Player** — entity with id, name, surname, birthDate, nationality, optional marketValue, clubs; manages its own extent

## Features (menu-driven CLI)
1. List all players
2. Filter players by club name
3. Save extent to binary file
4. Load extent from binary file
5. Add new player interactively
6. Remove player by ID

## Running
Open in IntelliJ IDEA or VS Code (Java Extension Pack), set `src/` as the source root, then run `Main`.

**Java version:** 17+
