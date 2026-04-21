# AirCore – T-SQL Section

## Environment

| | |
|---|---|
| **DBMS** | Microsoft SQL Server |
| **IDE** | SQL Server Management Studio (SSMS) / VS Code with mssql extension |
| **Compatibility** | SQL Server 2016+ (CREATE OR ALTER requires 2017+) |

---

## Execution Order

Run scripts **in this exact order**:

```
01_drop.sql        -- drops all objects (IF OBJECT_ID IS NOT NULL pattern)
02_create.sql      -- CREATE TABLE with IDENTITY + FK + CHECK + indexes
03_data.sql        -- INSERT: lookups → persons → flights → reservations → purchases
04_queries.sql     -- 20 SELECT queries (run selectively)
05_views.sql       -- 15 CREATE OR ALTER VIEW
06_procedures.sql  -- 15 CREATE OR ALTER PROCEDURE + test calls
07_triggers.sql    -- 15 triggers (AFTER + INSTEAD OF) + test DML
```

---

## File Contents

### 01_drop.sql
Uses `IF OBJECT_ID('name', 'type') IS NOT NULL DROP ...` pattern for safe re-runs. Object type codes: `'TR'` = trigger, `'V'` = view, `'P'` = procedure, `'U'` = table. `GO` separates batches.

### 02_create.sql
26 tables with `IDENTITY(1,1)` for auto-increment PKs. `NVARCHAR` used for all string columns (Unicode support). `NVARCHAR(MAX)` replaces Oracle `CLOB`. `DATETIME` used for timestamps. `GO` after each table ensures batch isolation.

### 03_data.sql
INSERT statements in FK-safe order. Date literals as `'YYYY-MM-DD'` strings (SQL Server implicit conversion). `GO` after each logical group.

### 04_queries.sql – 20 queries

| # | Topic | Technique |
|---|---|---|
| Q01–Q04 | Basic filtering | SELECT, JOIN, WHERE, CASE, GETDATE(), DATEDIFF, DATEADD |
| Q05–Q08 | Aggregations | GROUP BY, HAVING, NULLIF, CAST for percentage |
| Q09–Q11 | Subqueries | NOT EXISTS, scalar subquery, correlated |
| Q12–Q14 | CTEs | WITH clause, multiple chained CTEs, ISNULL |
| Q15 | Temp tables | `#local_temp` (session), `##global_temp` (all sessions), `SELECT INTO #temp`, `DROP TABLE IF EXISTS` |
| Q16–Q19 | Window functions | RANK, DENSE_RANK, ROW_NUMBER, LAG, LEAD, SUM OVER, NTILE, PERCENT_RANK, CUME_DIST |
| Q20 | PIVOT | Native T-SQL `PIVOT` operator (Oracle exclusive) |

### 05_views.sql – 15 views

| # | View | Technique |
|---|---|---|
| 1 | v_airports | Simple aggregate |
| 2 | v_active_aircraft | Filtered JOIN |
| 3 | v_employee_details | DATEDIFF for age/service years |
| 4 | v_passenger_details | LEFT JOIN, CAST(GETDATE() AS DATE) |
| 5 | v_flight_summary | DATEDIFF(MINUTE,...)/60 for hours |
| 6 | v_aircraft_maintenance_status | DATEADD health indicator |
| 7 | v_available_parking | EXISTS subquery |
| 8 | v_onboard_revenue_per_flight | Aggregation |
| 9 | v_pending_trainings | NULL filter, DATEDIFF |
| 10 | v_route_statistics | Conditional SUM with CASE |
| 11 | v_crew_assignments | Denormalised JOIN |
| 12 | v_reservation_status_summary | Conditional SUM |
| 13 | v_luggage_per_flight | 4-level JOIN chain |
| 14 | v_flight_load_factor | **View on view** |
| 15 | v_top_passengers | Window functions inside view |

### 06_procedures.sql – 15 procedures

| # | Procedure | Technique |
|---|---|---|
| 1 | GetFlightInfo | Simple SELECT, `IF NOT EXISTS`, `PRINT` |
| 2 | GetPassengerCount | OUTPUT params |
| 3 | NormaliseStatus | OUTPUT as IN OUT equivalent, `THROW` |
| 4 | ListPassengersByReservation | `DECLARE CURSOR / FETCH NEXT / @@FETCH_STATUS` |
| 5 | AddAircraft | `TRY/CATCH`, `THROW`, validation chain |
| 6 | MakeReservation | `BEGIN TRANSACTION`, `ROLLBACK`, `SCOPE_IDENTITY()` |
| 7 | PrintFlightReport | Procedure calling other procedures |
| 8 | ApplySalaryRaise | Set-based UPDATE, `@@ROWCOUNT` |
| 9 | SearchEmployees | `sp_executesql` with typed parameters |
| 10 | UpdateFlightStatus | Audit table, `SUSER_NAME()` |
| 11 | CheckInPassenger | Compound validation, OUTPUT param |
| 12 | GetFlightRevenueSummary | Multiple OUTPUT params |
| 13 | ScheduleMaintenance | `MERGE` (UPSERT) |
| 14 | PrintMonthlyRevenueReport | `#temp` table inside procedure |
| 15 | OnboardPassenger | Orchestration, nested TRY/CATCH |

### 07_triggers.sql – 15 triggers

| # | Trigger | Type | Technique |
|---|---|---|---|
| 1 | trg_validate_boarding_pass | AFTER INSERT | `inserted` table validation |
| 2 | trg_salary_cap | AFTER INSERT, UPDATE | `UPDATE(col)`, `inserted`+`deleted` |
| 3 | trg_validate_person | **INSTEAD OF INSERT** | Validates then performs INSERT manually |
| 4 | trg_prevent_overbooking | AFTER INSERT | Capacity check, ROLLBACK |
| 5 | trg_audit_flight_status | AFTER UPDATE | `inserted`+`deleted` change tracking |
| 6 | trg_auto_emergency_status | AFTER INSERT | Cross-table UPDATE |
| 7 | trg_validate_passport_expiry | AFTER INSERT | Multi-table join in trigger |
| 8 | trg_prevent_double_crew | **INSTEAD OF INSERT** | Conditional INSERT through trigger |
| 9 | trg_log_payment | AFTER INSERT | Audit log from `inserted` |
| 10 | trg_validate_maintenance | AFTER INSERT, UPDATE | Date validation |
| 11 | trg_restrict_aircraft_delete | **INSTEAD OF DELETE** | Blocks DELETE with business checks |
| 12 | trg_cascade_reservation | AFTER UPDATE | Set-based cascade |
| 13 | trg_purchase_batch_report | AFTER INSERT | Statement-level, `@@ROWCOUNT` |
| 14 | trg_salary_history | AFTER UPDATE | `inserted`+`deleted` for before/after |
| 15 | trg_instead_reservation | **INSTEAD OF INSERT on VIEW** | Makes non-updatable view insertable |

---

## T-SQL vs PL/SQL Quick Reference

| Want to... | PL/SQL | T-SQL |
|---|---|---|
| Get current datetime | `SYSDATE` | `GETDATE()` |
| Add 30 days | `date + 30` | `DATEADD(DAY, 30, date)` |
| Diff in days | `d1 - d2` | `DATEDIFF(DAY, d1, d2)` |
| Handle NULL | `NVL(val, 0)` | `ISNULL(val, 0)` |
| Raise error | `RAISE_APPLICATION_ERROR(-20001, msg)` | `THROW 50001, msg, 1` |
| Catch errors | `EXCEPTION WHEN ... THEN` | `BEGIN TRY ... END TRY BEGIN CATCH ... END CATCH` |
| Last inserted ID | `RETURNING id INTO v` | `SCOPE_IDENTITY()` |
| Row count after DML | `SQL%ROWCOUNT` | `@@ROWCOUNT` |
| Print to console | `DBMS_OUTPUT.PUT_LINE(msg)` | `PRINT msg` |
| Concat strings | `'a' \|\| 'b'` | `'a' + 'b'` |
| Auto-increment | Sequence + trigger | `IDENTITY(1,1)` |
| Bulk fetch | `BULK COLLECT INTO` | Set-based `INSERT ... SELECT` |
| Dynamic SQL | `OPEN cur FOR string` | `EXEC sp_executesql @sql, @params` |
| Upsert | `MERGE` | `MERGE` |
| Temp table | `CREATE GLOBAL TEMPORARY TABLE` | `CREATE TABLE #temp` |
