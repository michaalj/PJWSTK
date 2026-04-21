# Exercise 9 – Travel Agency API (Minimal APIs + Entity Framework Core)

**Topic:** Minimal APIs, EF Core, FluentValidation, service layer, transactions

## Description

A travel agency REST API managing clients and trips. Built with ASP.NET Core Minimal APIs and Entity Framework Core (database-first, scaffolded from SQL Server). Supports assigning clients to trips with full validation.

## Project Structure

```
9/
├── Endpoints/
│   ├── ClientsEndpoints.cs         # DELETE /api/clients/{id}
│   └── TripsEndpoints.cs           # GET /api/trips, POST /api/trips/{id}/clients
├── Models/
│   ├── AppDbContext.cs             # EF Core DbContext
│   ├── Client.cs
│   ├── Trip.cs
│   ├── ClientTrip.cs               # Junction table
│   └── Country.cs
├── Services/
│   ├── IClientService.cs / ClientService.cs
│   └── ITripService.cs / TripService.cs
├── RequestModels/
│   └── AssignAClientToTheTripRequestModel.cs
├── ResponseModels/
│   └── GetTripsResponseModel.cs
├── Validators/
│   └── AssignAClientToTheTripModelValidator.cs
├── Exceptions/
│   ├── BadRequestException.cs
│   └── NotFoundException.cs
└── Program.cs
```

## Endpoints

| Method | Route | Description |
|--------|-------|-------------|
| GET | `/api/trips` | List all trips with countries and assigned clients |
| POST | `/api/trips/{idTrip}/clients` | Assign a client to a trip |
| DELETE | `/api/clients/{idClient}` | Delete client (fails if assigned to trips) |

## Assignment Rules

- If client with given PESEL doesn't exist → create them automatically
- If client already exists → verify they're not already on this trip
- If trip doesn't exist → 404

## Configuration

Connection string in `appsettings.json` (SQL Server, database `Cw9`).

## Technology

- .NET 8, ASP.NET Core Minimal APIs, EF Core, FluentValidation
