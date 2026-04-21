# APBD – Advanced Database and Application Programming

Laboratory exercises for the APBD course at PJWSTK.

## Technology Stack

All exercises use **C# / .NET 8** with ASP.NET Core, Entity Framework Core, and SQL Server.

## Exercise Overview

| # | Topic | Key Concepts |
|---|-------|-------------|
| [1](1/) | Git Introduction | Branching, merging, version control |
| [2](2/) | OOP Container System | Inheritance, interfaces, custom exceptions |
| [3](3/) | Legacy Code Refactoring | SOLID, unit testing (xUnit), testability |
| [4](4/) | Animal Clinic REST API | ASP.NET Core, DI, in-memory data |
| [5](5/) | Animal API with SQL | SQL Server, parameterized queries, FluentValidation |
| [6](6/) | Warehouse Management | Async/await, SQL transactions, stored procedures |
| [7](7/) | LINQ Exercises | LINQ method chaining, query syntax, extension methods |
| [8](8/) | User Orders API | Raw SQL joins, DTO mapping |
| [9](9/) | Travel Agency API | Minimal APIs, EF Core, service layer |
| [10](10/) | Shopping Cart System | EF Core code-first, migrations, many-to-many |
| [11](11/) | JWT Authentication | JWT tokens, refresh tokens, ASP.NET Core Identity |

## Project Structure

Each numbered folder is a self-contained exercise:

```
APBD/
├── 1/   – Git intro (no code)
├── 2/   – OOP containers (console app)
├── 3/   – Refactoring + unit tests (multi-project solution)
├── 4/   – REST API with in-memory store
├── 5/   – REST API with SQL Server
├── 6/   – REST API with transactions and stored procedures
├── 7/   – LINQ tasks + test suite
├── 8/   – REST API with SQL joins
├── 9/   – Minimal API with EF Core
├── 10/  – REST API with EF Core migrations
└── 11/  – REST API with JWT authentication
```

## Prerequisites

- .NET 8 SDK
- SQL Server (for exercises 5, 6, 8, 9, 10, 11)
- Connection strings configured in `appsettings.json` per exercise

## Running an Exercise

```bash
cd <exercise-number>
dotnet restore
dotnet run        # for API projects
dotnet test       # for exercises 3 and 7
```
