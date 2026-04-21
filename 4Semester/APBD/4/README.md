# Exercise 4 – Animal Clinic REST API (In-Memory)

**Topic:** ASP.NET Core Web API, REST, Dependency Injection, in-memory data store

## Description

A RESTful API for an animal clinic with CRUD operations for animals and visit tracking. Data is stored in-memory using a `MockDb` singleton — no database required.

## Project Structure

```
4/
├── Controllers/
│   ├── AnimalsController.cs   # CRUD for animals
│   └── VisitsController.cs    # Visit management
├── Models/
│   ├── Animal.cs              # Animal model (id, name, category, weight, hair_colour)
│   ├── Visit.cs               # Visit model (date, animal ref, description, cost)
│   └── MockDb.cs              # In-memory database implementation
└── Program.cs
```

## Endpoints

| Method | Route | Description |
|--------|-------|-------------|
| GET | `/animals` | List all animals |
| GET | `/animals/{id}` | Get animal details |
| POST | `/animals` | Add new animal |
| PUT | `/animals/{id}` | Update animal |
| DELETE | `/animals/{id}` | Remove animal |
| GET | `/Visits/{Animal_id}` | Get visits for an animal |
| POST | `/Visits` | Add a new visit |

## How to Run

```bash
dotnet run --project APIapbd4.csproj
# Swagger UI available at https://localhost:{port}/swagger
```

## Technology

- .NET 8, ASP.NET Core, Swagger/Swashbuckle
