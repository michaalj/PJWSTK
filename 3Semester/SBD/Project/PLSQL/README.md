# AirCore – PL/SQL Section

## Environment

| | |
|---|---|
| **DBMS** | Oracle Database |
| **Schema** | `s27765` |
| **IDE** | SQL Developer / VS Code with Oracle Developer Tools |

---

## Execution Order

Run scripts **in this exact order**:

```
01_drop.sql        -- drops all tables, views, sequences, triggers (safe to re-run)
02_create.sql      -- CREATE TABLE + FK + UNIQUE + CHECK constraints + indexes
03_sequences.sql   -- CREATE SEQUENCE + BEFORE INSERT triggers (auto-increment)
04_data.sql        -- INSERT: lookups → persons → flights → reservations → purchases
05_queries.sql     -- 20 SELECT queries (run selectively)
06_views.sql       -- 15 CREATE OR REPLACE VIEW
07_cursors.sql     -- 15 anonymous PL/SQL cursor blocks
08_procedures.sql  -- 15 CREATE OR REPLACE PROCEDURE + test calls
09_triggers.sql    -- 15 CREATE OR REPLACE TRIGGER + test DML
```

---

## File Contents

### 01_drop.sql
Drops all objects in reverse dependency order using `BEGIN EXECUTE IMMEDIATE ... EXCEPTION WHEN OTHERS THEN NULL; END;` blocks. Safe to run on an empty schema.

### 02_create.sql
Full DDL: 26 tables with inline `CHECK`, `UNIQUE` constraints and `CASCADE` options. All FK constraints applied via `ALTER TABLE`. Non-clustered indexes on every FK column follow the FK section.

### 03_sequences.sql
21 sequences (`NOCACHE NOCYCLE`) and corresponding `BEFORE INSERT FOR EACH ROW` triggers. Trigger fires only when PK `IS NULL`, allowing explicit ID inserts in test data.

### 04_data.sql
INSERT statements in FK-safe order. Date literals use Oracle ANSI syntax (`DATE 'YYYY-MM-DD'`). Time-aware inserts use `TO_DATE('...', 'YYYY-MM-DD HH24:MI')`.

### 05_queries.sql – 20 queries

| # | Topic | Technique |
|---|---|---|
| Q01–Q04 | Basic filtering | SELECT, JOIN, WHERE, CASE, date arithmetic |
| Q05–Q08 | Aggregations | GROUP BY, HAVING, NULLIF, COUNT DISTINCT |
| Q09–Q11 | Subqueries | NOT EXISTS, scalar subquery, correlated |
| Q12–Q14 | CTEs | WITH clause, multiple chained CTEs |
| Q15 | Temp tables | `CREATE GLOBAL TEMPORARY TABLE ON COMMIT PRESERVE ROWS`, INSERT INTO temp, JOIN temp with live data |
| Q16–Q20 | Window functions | RANK, DENSE_RANK, ROW_NUMBER, LAG, LEAD, SUM OVER, NTILE, PERCENT_RANK, CUME_DIST, FIRST_VALUE, LAST_VALUE, moving AVG |

### 06_views.sql – 15 views

| # | View | Technique |
|---|---|---|
| 1 | v_airports | Simple aggregate |
| 2 | v_active_aircraft | Filtered JOIN |
| 3 | v_employee_details | Multi-join, MONTHS_BETWEEN, conditional COUNT |
| 4 | v_passenger_details | LEFT JOIN, CASE, date comparison |
| 5 | v_flight_summary | Wide JOIN, duration calc |
| 6 | v_aircraft_maintenance_status | CASE health indicator |
| 7 | v_available_parking | EXISTS subquery |
| 8 | v_onboard_revenue_per_flight | Aggregation |
| 9 | v_pending_trainings | NULL filter |
| 10 | v_route_statistics | CASE aggregation |
| 11 | v_crew_assignments | Denormalised JOIN |
| 12 | v_reservation_status_summary | Conditional SUM |
| 13 | v_luggage_per_flight | 4-level JOIN chain |
| 14 | v_flight_load_factor | **View on view** |
| 15 | v_top_passengers | Window functions inside view |

### 07_cursors.sql – 15 cursors

| # | Type | Technique |
|---|---|---|
| 1 | Implicit | `SQL%ROWCOUNT` after DML |
| 2 | Explicit | `OPEN / FETCH / CLOSE`, `%NOTFOUND` |
| 3 | Cursor FOR loop | Implicit open/close |
| 4 | Parameterised | Formal parameter, reused for two flights |
| 5 | `%ROWTYPE` | Whole-row variable |
| 6 | `%TYPE` | Column-anchored variables |
| 7 | `%NOTFOUND` + `%ROWCOUNT` | Both attributes together |
| 8 | `FOR UPDATE` / `CURRENT OF` | Lock and update current row |
| 9 | Nested cursors | Outer flight cursor → inner crew cursor |
| 10 | `BULK COLLECT` | Fetch all rows into collection at once |
| 11 | `BULK COLLECT LIMIT` | Batch processing (memory-safe chunks) |
| 12 | `SYS_REFCURSOR` (weak) | Dynamic query selection at runtime |
| 13 | Exception inside loop | Per-row error handling |
| 14 | Running subtotals | Category grouping with running total |
| 15 | Dynamic SQL cursor | `OPEN v_cursor FOR string`, flexible ORDER BY |

### 08_procedures.sql – 15 procedures

| # | Procedure | Technique |
|---|---|---|
| 1 | GetFlightInfo | IN param, SELECT INTO, DBMS_OUTPUT |
| 2 | GetPassengerCount | OUT params, CASE |
| 3 | NormaliseStatus | IN OUT param |
| 4 | ListPassengersByReservation | Explicit cursor with parameter |
| 5 | AddAircraft | User-defined exceptions, PRAGMA EXCEPTION_INIT |
| 6 | MakeReservation | SAVEPOINT, ROLLBACK TO, multi-table INSERT |
| 7 | PrintFlightReport | Procedure calling other procedures |
| 8 | ApplySalaryRaise | BULK COLLECT + FORALL |
| 9 | SearchEmployees | Dynamic SQL with SYS_REFCURSOR |
| 10 | UpdateFlightStatus | Audit table INSERT, COMMIT |
| 11 | CheckInPassenger | Compound validation, RETURNING INTO |
| 12 | GetFlightRevenueSummary | Multiple OUT params, NVL |
| 13 | ScheduleMaintenance | MERGE-style logic, conditional INSERT/UPDATE |
| 14 | PrintMonthlyRevenueReport | BULK COLLECT + analytics |
| 15 | OnboardPassenger | Orchestration, SAVEPOINT, chained procedures |

### 09_triggers.sql – 15 triggers

| # | Trigger | Type | Technique |
|---|---|---|---|
| 1 | trg_validate_boarding_pass | BEFORE INSERT | Reservation existence check |
| 2 | trg_salary_cap | BEFORE INSERT/UPDATE | INSERTING/UPDATING conditionals |
| 3 | trg_validate_person | BEFORE INSERT | PESEL, gender, DOB validation |
| 4 | trg_prevent_overbooking | BEFORE INSERT | Capacity check via subquery |
| 5 | trg_audit_flight_status | AFTER UPDATE | :OLD vs :NEW, audit INSERT |
| 6 | trg_auto_emergency_status | BEFORE INSERT | Cross-table UPDATE from trigger |
| 7 | trg_validate_passport_expiry | BEFORE INSERT | FK traversal, date check |
| 8 | trg_prevent_double_crew | BEFORE INSERT | Uniqueness beyond PK |
| 9 | trg_log_payment | AFTER INSERT | Audit log table |
| 10 | trg_validate_maintenance | BEFORE INSERT/UPDATE | Multi-condition business rule |
| 11 | trg_restrict_aircraft_delete | BEFORE DELETE | Referential protection |
| 12 | trg_cascade_reservation | AFTER UPDATE | Cascading business logic |
| 13 | trg_purchase_batch_report | AFTER INSERT (statement) | Statement-level trigger |
| 14 | trg_compound_flight_audit | COMPOUND | All 4 timing points |
| 15 | trg_auto_parking_release | BEFORE UPDATE | Workflow automation |
