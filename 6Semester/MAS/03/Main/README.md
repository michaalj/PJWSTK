# MAS-03: Advanced Inheritance and Specialization Patterns

## Topic
Four distinct OOP patterns for handling inheritance, polymorphism, and dynamic class behavior.

## UML Diagram
![Assignment diagram](../Zadanie - MAS-03 (1).png)

## Packages

### `inheritance` — Multiple Inheritance via Interface + Polymorphism
- `Plane` (abstract) → `PassengerPlane`, `CargoPlane`
- `PassengerCargo` extends `PassengerPlane` and implements `CargoFeature` interface, composing a `CargoPlane` internally
- Demonstrates polymorphic `getWeight()` dispatch

### `overlapping` — Overlapping Specialization
- `Person` can simultaneously hold a `Passenger` role (has document) and/or an `Employee` role (has nationalId)
- Roles are stored as separate objects with a back-reference to the owning `Person`
- Adding/removing a role does not affect the other role

### `multiaspect` — Multi-Aspect (Dynamic Role)
- `Airplane` base class supports two mutually exclusive range aspects: `LONG_RANGE` or `SHORT_RANGE`
- `PassengerAirplane` and `CargoAirplane` extend `Airplane`
- Aspect-specific attributes (e.g. fuelCapacity, turnAroundTime) return `null` when the wrong aspect is active

### `dynamic` — Dynamic Inheritance (Runtime Class Change)
- `Opener` (abstract) with subclasses `PocketKnife` and `Knife`
- Wrapping constructors transfer `productionYear` from the old object and remove it from the extent
- Simulates changing an object's class at runtime while preserving its identity

## Running
Open in IntelliJ IDEA or VS Code (Java Extension Pack), set `src/` as the source root, run `Main`.

**Java version:** 17+
