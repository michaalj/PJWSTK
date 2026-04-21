# AirCore – Airline Database System

## Overview

Academic database project modelling the core operations of a commercial airline.  
Covers passenger management, employee records, flight operations, aircraft maintenance, in-flight services, reservations and payments.

**DBMS:** Oracle SQL (compatible with 9i+)  
**Course:** Relational Databases (RBD) – 2nd Semester, PJATK  
**Schema:** 26 tables, 10 views, 20 queries (including window functions), 15 integrity tests

---

## Tech Stack

| Component | Technology |
|---|---|
| Database | Oracle Database |
| SQL dialect | Oracle SQL |
| IDE | Visual Studio Code |
| DB Extension | Oracle Developer Tools for VS Code |
| Modelling tool | Redgate Data Modeler |

---

## Project Structure

```
AirCore/
│
├── README.md
│
├── docs/
│   ├── erd.png                      -- Entity-Relationship Diagram
│   └── requirements.md              -- Project requirements
│
└── sql/
    ├── 00_drop.sql                  -- Drop all objects (safe to re-run)
    ├── 01_tables.sql                -- CREATE TABLE statements
    ├── 02_constraints.sql           -- FK / CHECK / UNIQUE constraints
    ├── 03_sequences.sql             -- Sequences + BEFORE INSERT triggers
    ├── 04_indexes.sql               -- Performance indexes on FK columns
    ├── 05_reference_data.sql        -- Lookup / reference data
    ├── 06_core_data.sql             -- Core entities (persons, employees, aircraft)
    ├── 07_relationship_data.sql     -- Transactional data (flights, reservations, purchases)
    ├── 08_views.sql                 -- 10 business views
    ├── 09_queries.sql               -- 20 queries (Q01-Q12 operational + Q13-Q20 window functions)
    └── 10_tests.sql                 -- 15 integrity tests + summary scorecard
```

---

## Script Execution Order

Run scripts **in this exact order**. Each file depends on the previous one.

```
1.  sql/00_drop.sql              -- clears the schema (safe to re-run)
2.  sql/01_tables.sql            -- creates all tables
3.  sql/02_constraints.sql       -- adds FK, CHECK, UNIQUE constraints
4.  sql/03_sequences.sql         -- creates sequences and auto-increment triggers
5.  sql/04_indexes.sql           -- adds indexes on FK columns
6.  sql/05_reference_data.sql    -- inserts lookup data (statuses, positions, airports...)
7.  sql/06_core_data.sql         -- inserts persons, employees, passengers, aircraft
8.  sql/07_relationship_data.sql -- inserts flights, reservations, boarding passes, purchases
9.  sql/08_views.sql             -- creates 10 business views
10. sql/09_queries.sql           -- run selectively to explore the data
11. sql/10_tests.sql             -- all result sets should return 0 rows
```

To reset and start over, re-run from `00_drop.sql`.

---

## Entity Overview

| Table | Purpose |
|---|---|
| `Person` | Super-type for Employee and Passenger (ISA hierarchy) |
| `Passport` | Travel document – optional for passenger (domestic flights) |
| `Employee` | Staff member – salary, position, employment type |
| `Position` | Job title lookup |
| `EmploymentType` | Employment contract type lookup |
| `Training` | Certifications – completed and in progress |
| `RequiredTraining` | M:N – required trainings per position |
| `Competence` | M:N – completed trainings per employee (with result and validity) |
| `Passenger` | Traveller linked to a Person and optional Passport |
| `Airport` | Airport with IATA code |
| `ParkingSlot` | Individual aircraft parking bays per airport |
| `AircraftType` | Aircraft model (capacity, fuel) |
| `Aircraft` | Individual airframe (registration, flight hours, cycles) |
| `FlightStatus` | Flight status lookup |
| `Flight` | Scheduled route between two airports |
| `FlightCrew` | M:N – crew assignments per flight |
| `EmergencyLanding` | Unplanned diversion event linked to a flight |
| `AircraftParking` | History of aircraft occupying parking slots |
| `MaintenanceCompany` | External MRO provider |
| `AircraftMaintenance` | M:N – maintenance records per aircraft and company |
| `Product` | In-flight catalogue items |
| `Reservation` | Passenger booking for a flight (seat class + status) |
| `Payment` | Payment for a reservation (currency, method, status) |
| `Boarding_Pass` | Boarding pass issued per confirmed reservation |
| `Luggage` | Checked baggage linked to a boarding pass |
| `Onboard_Purchase` | In-flight purchase linked to a boarding pass |

---

## Key Design Decisions

**ISA inheritance pattern** — `Person` is the super-type for both `Employee` and `Passenger`. Personal data is stored once; sub-types add domain-specific attributes. Name or date-of-birth changes are atomic.

**Sequences + BEFORE INSERT triggers** — classic Oracle auto-increment pattern, compatible with all Oracle versions. Each trigger fires only when the PK column is NULL, allowing explicit values in test data without bypassing the sequence.

**`Boarding_Pass` via `Reservation`** — the boarding pass does not duplicate `Passenger_id` or `Flight_id`; those are accessed through a JOIN on `Reservation`. This eliminates a 3NF violation present in the original schema generated by Redgate.

**`Competence` with surrogate PK** — allows the same employee to repeat the same training (refresher courses). `Completion_date IS NULL` represents a training currently in progress.

**`AircraftParking.Flight_id NULL`** — an aircraft may be parked without an associated flight (overnight storage, pre-maintenance hold).

**`Payment.Currency CHAR(3)`** — the system handles international routes; currency is mandatory and validated with `REGEXP_LIKE` to enforce ISO 4217 format.

**Indexes on every FK column** — Oracle does not automatically index FK columns. Without explicit indexes every JOIN on a FK results in a full table scan.

**`AircraftType` separated from `Aircraft`** — model-level data (capacity, fuel) is stored once in `AircraftType`; individual airframe data (registration, flight hours, cycles) lives in `Aircraft`.

---

## Window Functions Demonstrated (Q13–Q20)

| Query | Function | Business use case |
|---|---|---|
| Q13 | `RANK()` + `DENSE_RANK()` | Employee seniority ranking within each position |
| Q14 | `ROW_NUMBER()` | Ordered seat map per flight |
| Q15 | `SUM() OVER` | Running revenue total per flight |
| Q16 | `LAG()` / `LEAD()` | Gap between consecutive departures on the same route |
| Q17 | `NTILE(4)` | Employee service quartile segmentation |
| Q18 | `AVG() OVER` with ROWS frame | 3-flight moving average revenue per route |
| Q19 | `FIRST_VALUE()` / `LAST_VALUE()` | Best and worst revenue flight per route |
| Q20 | `PERCENT_RANK()` + `CUME_DIST()` | Passenger loyalty tier segmentation |
