# SBD Labs — Database Systems

This repository contains solutions to laboratory exercises from the **SBD (Database Systems)** course. The labs cover SQL querying, procedural extensions (T-SQL and PL/SQL), cursors, and triggers.

---

## Repository Structure

```
Labs/
├── 02/
│   └── PLSQL_Lab02.sql                     # Basic SQL queries (Oracle SQL)
├── 04/
│   └── TSQL_Lab04.sql                      # T-SQL basics: variables, IF, procedures
├── 05/
│   └── TSQL_Lab05.sql                      # T-SQL cursors
├── 06/
│   └── TSQL_Lab06.sql                      # T-SQL triggers
├── 10/
│   └── PLSQL_Lab10.sql                     # PL/SQL basics: blocks, exceptions, procedures
├── 11/
│   └── PLSQL_Lab11.sql                     # PL/SQL cursors
├── 12/
│   └── PLSQL_Lab12.sql                     # PL/SQL triggers
├── Extras/
│   ├── TSQL_Extras_01_BasicTasks.sql       # T-SQL: variables, cursors, REKRUTACJA import
│   ├── TSQL_Extras_02_Procedures.sql       # T-SQL: stored procedures
│   ├── TSQL_Extras_03_CursorProcedures.sql # T-SQL: procedures with cursors, salary grid
│   ├── TSQL_Extras_04_Triggers.sql         # T-SQL: triggers (OCENA, DYDAKTYK, STUDENT, BUDZET, ROCZNIK)
│   ├── TSQL_Extras_05_AdditionalTasks.sql  # T-SQL: WYDZIAL, missing grades, group size, averages
│   ├── PLSQL_Extras_01_BasicTasks.sql      # PL/SQL: variables, cursors, REKRUTACJA import
│   ├── PLSQL_Extras_02_Procedures.sql      # PL/SQL: stored procedures
│   ├── PLSQL_Extras_03_CursorProcedures.sql# PL/SQL: procedures with cursors, salary grid
│   ├── PLSQL_Extras_04_Triggers.sql        # PL/SQL: triggers (OCENA, DYDAKTYK, STUDENT, BUDZET, ROCZNIK)
│   └── PLSQL_Extras_05_AdditionalTasks.sql # PL/SQL: WYDZIAL, missing grades, group size, averages
├── .gitignore
└── README.md
```

---

## Lab Overview

| Lab | File prefix | Technology | Topic |
|-----|-------------|------------|-------|
| 02  | `PLSQL_`    | Oracle SQL | Basic SELECT queries, subqueries, JOINs, GROUP BY |
| 04  | `TSQL_`     | T-SQL (MS SQL Server) | Variables, IF/ELSE, stored procedures, OUTPUT params |
| 05  | `TSQL_`     | T-SQL (MS SQL Server) | Cursors with WHILE loop, views |
| 06  | `TSQL_`     | T-SQL (MS SQL Server) | AFTER / INSTEAD OF triggers, Inserted/Deleted tables |
| 10  | `PLSQL_`    | Oracle PL/SQL | Anonymous blocks, exceptions, procedures, OUT params |
| 11  | `PLSQL_`    | Oracle PL/SQL | Explicit cursors, LOOP, views |
| 12  | `PLSQL_`    | Oracle PL/SQL | BEFORE / AFTER / INSTEAD OF triggers, :OLD / :NEW |

---

## Extras Overview

The `Extras/` folder contains solutions to a supplementary exercise set using a **university database (UCZELNIA)** with tables: `OSOBA`, `DYDAKTYK`, `STUDENT`, `STOPIEN`, `KATEDRA`, `PRZEDMIOT`, `OCENA`, `MIASTO`, `PANSTWO`, `GRUPA`, `STUDENTGRUPA`, `REKRUTACJA`.

| File | Technology | Topic |
|------|------------|-------|
| `TSQL_Extras_01_BasicTasks`        | T-SQL  | Row count, conditional insert (Celestyna Cykoria), gender cursor, REKRUTACJA → OSOBA/STUDENT import |
| `TSQL_Extras_02_Procedures`        | T-SQL  | Students by year (3 return methods), move residents, add subject, add lecturer with boss |
| `TSQL_Extras_03_CursorProcedures`  | T-SQL  | Salary adjustment cursor, SALARY_GRID fill + correlated UPDATE |
| `TSQL_Extras_04_Triggers`          | T-SQL  | Prevent OCENA delete, prevent deleting lecturers with subordinates, auto-generate index + bank account, minimum salary correction, BUDZET sync, ROCZNIK sync |
| `TSQL_Extras_05_AdditionalTasks`   | T-SQL  | WYDZIAL table + dean assignment, missing grades report with temp table, group size trigger, GRUPA average grade with CTE |
| `PLSQL_Extras_01_BasicTasks`       | PL/SQL | Same tasks as T-SQL 01 — Oracle dialect, uses sequences |
| `PLSQL_Extras_02_Procedures`       | PL/SQL | Same tasks as T-SQL 02 — Oracle dialect, OUT parameters |
| `PLSQL_Extras_03_CursorProcedures` | PL/SQL | Same tasks as T-SQL 03 — Oracle dialect, FOR loop cursors |
| `PLSQL_Extras_04_Triggers`         | PL/SQL | Same tasks as T-SQL 04 — Oracle dialect, :NEW/:OLD, raise_application_error |
| `PLSQL_Extras_05_AdditionalTasks`  | PL/SQL | Same tasks as T-SQL 05 — Oracle dialect, sequences, global temp table, subquery UPDATE |

---

## Database Schema

### Labs 02 / 04 / 05 / 06 / 10 / 11 / 12 — Shop database

- **T_Osoba** — people (id, imie, nazwisko)
- **T_Pracownik** — employees (id FK→T_Osoba, pensja, szef)
- **T_Stanowisko** — positions (id, nazwa)
- **T_Zatrudnienie** — employment history (pracownik FK, stanowisko FK, Od, Do)
- **T_Produkt** — products (id, nazwa, cena, kategoria FK)
- **T_Kategoria** — categories (id, nazwa)
- **T_Zakup** — purchases (id, data, klient FK→T_Osoba)
- **T_ListaProduktow** — purchase items (zakup FK, produkt FK, ilosc)
- **T_Zaopatrzenie** — supply orders (id, data)
- **T_ZaopatrzenieProdukt** — supply order items (zaopatrzenie FK, produkt FK, ilosc)

### Extras — University database (UCZELNIA)

- **OSOBA** — people (IdOsoba PK, Imie, Nazwisko, Plec, DataUrodzenia, PESEL, IdMiasto FK, IdPanstwo FK)
- **DYDAKTYK** — lecturers (IdOsoba PK/FK, IdStopien FK, IdPrzelozony FK, Placa)
- **STOPIEN** — academic degrees (IdStopien PK, Nazwa)
- **STUDENT** — students (IdOsoba PK/FK, NrIndeksu, DataRekrutacji, KontoWplat)
- **KATEDRA** — departments (IdKatedra PK, Nazwa)
- **DYDAKTYK_KATEDRA** — lecturer-department assignments
- **PRZEDMIOT** — subjects (IdPrzedmiot PK, Nazwa, Symbol)
- **OCENA** — grades (IdOsoba FK, IdPrzedmiot FK, Ocena)
- **MIASTO** — cities (IdMiasto PK, Nazwa)
- **PANSTWO** — countries (IdPanstwo PK, Nazwa)
- **GRUPA** — student groups (IdGrupa PK, Nazwa, AverageGrade)
- **STUDENTGRUPA** — student-group assignments (IdOsoba FK, IdGrupa FK)
- **REKRUTACJA** — recruitment staging table (Imie, Nazwisko, DataUrodzenia, Obywatelstwo)
- **WYDZIAL** — faculties (IdWydzial PK, Wydzial, IdDziekan FK)
- **BUDZET** — total salary budget (Wartosc, DataAktualizacji)
- **ROCZNIK** — student count by year (Rok UNIQUE, Liczba, DataAktualizacji)
- **SALARY_GRID** — salary grid by degree (IdStopien FK, Rate)

---

## How to Run

### T-SQL (Labs 04, 05, 06 and TSQL Extras)
Use **Microsoft SQL Server** (2016+) or **Azure SQL Database**.
Run in SQL Server Management Studio (SSMS) or Azure Data Studio.

```sql
USE YourDatabaseName;
GO
-- paste contents of TSQL_*.sql
```

### PL/SQL (Labs 02, 10, 11, 12 and PLSQL Extras)
Use **Oracle Database** (12c+) in SQL*Plus, SQL Developer, or Vertabelo SQL Editor.

```sql
-- Enable output before running PL/SQL blocks
SET SERVEROUTPUT ON;
-- paste contents of PLSQL_*.sql
```

For PL/SQL Extras, create sequences before running the scripts (run once per schema):
```sql
CREATE SEQUENCE SEQ_OSOBA    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_DYDAKTYK START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_WYDZIAL  START WITH 1 INCREMENT BY 1 NOCACHE;
```

---

## Notes

- Files contain **solutions only** — no schema creation or drop scripts (except helper tables defined within tasks).
- All comments, variable names, and output messages are in **English**.
- The `/` delimiter at the end of PL/SQL blocks is required in SQL*Plus / SQL Developer.
- Some tasks build on previous ones within the same file — run them top to bottom.
- PL/SQL Extras use Oracle sequences (`SEQ_OSOBA`, etc.) for primary key generation instead of `IDENTITY`.
- T-SQL Extras use `SCOPE_IDENTITY()` / `@@IDENTITY` for auto-generated keys.
- The `REKRUTACJA` table and its `INSERT` statements are included in `Extras_01` files — run them before `Extras_02+` tasks that reference student data.