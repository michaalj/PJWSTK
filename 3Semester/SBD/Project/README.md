# AirCore – Database Systems Project

## Overview

Academic project for the **Database Systems (SBD)** course – 3rd Semester, PJATK.  
The same AirCore airline schema is implemented in two SQL dialects to demonstrate
the differences, capabilities, and best practices of each platform.

**Schema:** 26 tables · 15 views · 20 queries · 15 procedures · 15 triggers  
**PLSQL dialect:** Oracle SQL + PL/SQL (Oracle Database)  
**TSQL dialect:** T-SQL (Microsoft SQL Server)

---

## Project Structure

```
SBD/
│
├── README.md                         -- this file
│
└── Project/
    │
    ├── docs/
    │   ├── erd.png                   -- Entity-Relationship Diagram
    │   └── requirements.md           -- Project requirements
    │
    ├── PLSQL/
    │   ├── README.md                 -- PL/SQL section guide
    │   ├── 01_drop.sql
    │   ├── 02_create.sql
    │   ├── 03_sequences.sql
    │   ├── 04_data.sql
    │   ├── 05_queries.sql
    │   ├── 06_views.sql
    │   ├── 07_cursors.sql
    │   ├── 08_procedures.sql
    │   └── 09_triggers.sql
    │
    └── TSQL/
        ├── README.md                 -- T-SQL section guide
        ├── 01_drop.sql
        ├── 02_create.sql
        ├── 03_data.sql
        ├── 04_queries.sql
        ├── 05_views.sql
        ├── 06_procedures.sql
        └── 07_triggers.sql
```

---

## Key Dialect Differences

| Feature | PL/SQL (Oracle) | T-SQL (SQL Server) |
|---|---|---|
| Auto-increment | `CREATE SEQUENCE` + `BEFORE INSERT` trigger | `IDENTITY(1,1)` in column definition |
| Current date/time | `SYSDATE` / `SYSTIMESTAMP` | `GETDATE()` / `GETUTCDATE()` |
| Date arithmetic | `date + 30` (days as NUMBER) | `DATEADD(DAY, 30, date)` |
| Date difference | `date1 - date2` (returns days) | `DATEDIFF(unit, date1, date2)` |
| NULL coalescing | `NVL(val, default)` | `ISNULL(val, default)` |
| String concat | `\|\|` operator | `+` operator |
| Unlimited text | `CLOB` | `NVARCHAR(MAX)` |
| Print output | `DBMS_OUTPUT.PUT_LINE` | `PRINT` |
| Row-level triggers | `FOR EACH ROW` clause | Always statement-level; use `inserted`/`deleted` |
| INSTEAD OF triggers | Not available | Fully supported (on tables and views) |
| :NEW / :OLD values | `:NEW.col` / `:OLD.col` | `inserted.col` / `deleted.col` virtual tables |
| Explicit cursors | `OPEN / FETCH / CLOSE` | `DECLARE CURSOR / OPEN / FETCH NEXT / CLOSE / DEALLOCATE` |
| Bulk operations | `BULK COLLECT` + `FORALL` | Set-based `UPDATE` / `INSERT ... SELECT` |
| Dynamic SQL | `OPEN cursor FOR string` | `EXEC sp_executesql @sql, @params, ...` |
| Transaction control | `COMMIT` / `ROLLBACK` / `SAVEPOINT` | `BEGIN TRAN` / `COMMIT` / `ROLLBACK` / `SAVE TRAN` |
| Error handling | `EXCEPTION` block | `TRY / CATCH` block |
| Raise error | `RAISE_APPLICATION_ERROR(-20xxx, msg)` | `THROW 5xxxx, msg, 1` |
| Temp tables | `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT` | `#local_temp` / `##global_temp` (in tempdb) |
| PIVOT | Manual with `CASE WHEN` | Native `PIVOT` operator |
| UPSERT | `MERGE` (Oracle 9i+) | `MERGE` (SQL Server 2008+) |
| View INSTEAD OF | Not available | Supported – makes non-updatable views insertable |

---

## Schema – Entity Overview

| Table | Purpose |
|---|---|
| `Person` | Super-type for Employee and Passenger (ISA hierarchy) |
| `Passport` | Travel document – optional for domestic passengers |
| `Employee` | Staff with salary, position, employment type |
| `Position` | Job title lookup |
| `EmploymentType` | Contract type lookup |
| `Training` | Certifications – completed and in progress |
| `RequiredTraining` | M:N – required trainings per position |
| `Competence` | M:N – employee training results with validity |
| `Passenger` | Traveller linked to Person and optional Passport |
| `Airport` | Airport with IATA code |
| `ParkingSlot` | Individual aircraft parking bays |
| `AircraftType` | Model-level data (capacity, fuel) |
| `Aircraft` | Individual airframe (registration, hours, cycles) |
| `FlightStatus` | Status lookup |
| `Flight` | Route between two airports |
| `FlightCrew` | M:N – crew per flight |
| `EmergencyLanding` | Unplanned diversion event |
| `AircraftParking` | Parking history |
| `MaintenanceCompany` | External MRO provider |
| `AircraftMaintenance` | M:N – service records |
| `Product` | In-flight catalogue |
| `Reservation` | Passenger booking |
| `Payment` | Payment for reservation |
| `Boarding_Pass` | Issued per confirmed reservation |
| `Luggage` | Checked baggage per boarding pass |
| `Onboard_Purchase` | In-flight purchase |
