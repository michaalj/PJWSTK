# Exercise 5 – Animal API with SQL Server & Validation

**Topic:** ASP.NET Core, SQL Server, parameterized queries, FluentValidation

## Description

An extension of the Animal API using a real SQL Server database instead of in-memory storage. Adds input validation with FluentValidation and proper parameterized SQL to prevent injection.

## Project Structure

```
5/
├── Controller/
│   └── AnimalsController.cs   # CRUD endpoints using raw SqlClient
├── DTOs/
│   ├── CreateAnimalDTO.cs     # Request/Response DTOs
│   ├── GetAnimalsDTO.cs
│   └── UpdateAnimalsDTO.cs
├── Validators/
│   ├── Validators.cs                    # DI registration helper
│   ├── AnimalCreateRequestValidator.cs  # FluentValidation rules
│   └── AnimalEditRequestValidator.cs
└── Program.cs
```

## Database Schema

```sql
CREATE TABLE Animal (
    IdAnimal    INT IDENTITY PRIMARY KEY,
    Name        NVARCHAR(200) NOT NULL,
    Description NVARCHAR(200) NULL,
    Category    NVARCHAR(200) NOT NULL,
    Area        NVARCHAR(200) NOT NULL
)
```

## Endpoints

| Method | Route | Description |
|--------|-------|-------------|
| GET | `/animal?orderBy=name` | List animals (sortable by name/description/category/area) |
| POST | `/animal` | Create animal |
| PUT | `/animal/{IdAnimal}` | Update animal |
| DELETE | `/animal/{idAnimal}` | Delete animal |

## Configuration

Set the SQL Server connection string in `appsettings.json`:
```json
{
  "ConnectionStrings": {
    "Default": "Server=localhost,1433;Database=YourDb;..."
  }
}
```

## Technology

- .NET 8, ASP.NET Core, System.Data.SqlClient, FluentValidation
