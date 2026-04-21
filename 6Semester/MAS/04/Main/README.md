# MAS-04: OCL Constraints

## Topic
Implementation of four different OCL constraint types enforced in Java code.

## UML Diagram
![Assignment diagram](../Zadanie - MAS-04 (1).png)

## Packages and Constraints

### `UniqueAttribute` — {unique} + Attribute Constraint
- **Terminal**: numeric ID must be globally unique — enforced via a static `Set<Integer>`; throws exception on duplicate
- **Gate**: status attribute is constrained to only `"free"` or `"occupied"` — any other value throws an exception
- **CheckIn**: additional class linked to Terminal

### `Subset` — {subset} Constraint
- A `Footballer` can be `captainIn` a team only if they already belong to that team (`teams` collection)
- `captainIn` ⊆ `teams` is enforced in `becomeCaptain()` and maintained on removal

### `Ordered` — {ordered} Constraint
- `Artist` maintains exhibitions in an `ArrayList` (insertion-ordered) instead of a `HashSet`
- The `showExhibitions()` method displays them in the order they were added

### `MyConstraint` — Custom Business Constraint
- A `Pianist` can only `playConcert()` if they slept at least 8 hours (`hoursSleptLastNight >= 8.0`)
- Violation throws `NotEnoughSleepException`

## Running
Open in IntelliJ IDEA or VS Code (Java Extension Pack), set `src/` as the source root, run `Main`.

**Java version:** 17+
