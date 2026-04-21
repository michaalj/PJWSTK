# Exercise 3 – Legacy Code Refactoring

**Topic:** Refactoring, unit testing, SOLID principles

## Description

Refactoring a legacy `UserService` codebase to improve readability and testability **without changing the public interface**. The `UserDataAccess` class is marked as legacy and cannot be modified.

## Project Structure

```
3/
├── LegacyApp/
│   ├── User.cs                # User entity model
│   ├── UserService.cs         # Main service (refactored)
│   ├── UserDataAccess.cs      # Legacy — do not modify
│   ├── UserCreditService.cs   # Simulates remote credit check service
│   ├── Client.cs              # Client entity with type info
│   └── ClientRepository.cs    # Simulates remote database access
├── LegacyApp.Tests/
│   └── UserServiceTest.cs     # 12 unit tests (xUnit)
└── LegacyAppConsumer/
    └── Program.cs             # Consumer demonstrating usage
```

## Business Logic

`UserService.AddUser()` validates:

1. First name and last name must not be empty
2. Email must contain `@` and `.`
3. User must be at least **21 years old**
4. Credit limit based on client type:
   - `VeryImportantClient` — no credit limit required
   - `ImportantClient` — credit limit doubled
   - `NormalClient` — standard credit limit (minimum 500 required)

## How to Run

```bash
dotnet build RefactoringExample.sln
dotnet test LegacyApp.Tests/LegacyApp.Tests.csproj
```

## Technology

- .NET 8, xUnit, JetBrains.Annotations
