# MAS-02: Associations, Composition, and Qualified Associations

## Topic
Implementation of various UML association types between classes in an aviation domain.

## UML Diagram
![Assignment diagram](../Zadanie - Mas-02.png)

## Domain
Aviation system — planes, airports, engines, pilots, and technical services.

## Key Concepts
| Concept | Implementation |
|---|---|
| Many-to-many association | `Plane` ↔ `Airport` (bidirectional, maintained on both sides) |
| Composition | `Plane` → `Engine` (engine created via `plane.createEngine()`, deleted with plane) |
| Association with attribute | `Service` links `TechnicalPersonnel` ↔ `Plane` with description and date range |
| Qualified association | `Pilot` holds `Map<String, Plane>` where the qualifier is the certificate name |
| Cascading delete | Removing a `Plane` removes its engines, services, and pilot links |

## Classes
- **Plane** — brand, model, capacity; manages airports, engines, services, pilots
- **Airport** — IATA code, location; manages planes
- **Engine** — created only through `Plane.createEngine()` (composition enforced)
- **Pilot** — qualified by certificate name → plane mapping
- **Service** — association class with from/to dates linking personnel to plane
- **TechnicalPersonnel** — maintains a list of services

## Running
Open in IntelliJ IDEA or VS Code (Java Extension Pack), set `src/` as the source root, run `Main`.

**Java version:** 17+
