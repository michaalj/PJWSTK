# Exercise 11 – JWT Authentication System

**Topic:** JWT tokens, refresh tokens, ASP.NET Core Identity, security

## Description

A secure authentication API using JWT bearer tokens with ASP.NET Core Identity. Supports user registration, login, and token refresh flows. Refresh tokens are persisted to the database.

## Project Structure

```
11/
├── Controllers/
│   ├── AuthController.cs       # register, login, refresh endpoints
│   ├── TestController.cs       # Protected endpoint examples
│   └── TutorialController.cs   # API documentation endpoint
├── DbContext/
│   └── DatabaseContext.cs      # EF Core + Identity
├── Models/
│   └── UserRefreshToken.cs     # Stored refresh token entity
├── Extensions/
│   └── ExceptionMiddlewareExtensions.cs  # Global error handling
└── Program.cs
```

## Endpoints

| Method | Route | Description |
|--------|-------|-------------|
| POST | `/api/auth/register` | Register a new user |
| POST | `/api/auth/login` | Login → returns JWT + refresh token |
| POST | `/api/auth/refresh` | Exchange refresh token for new JWT |

## Token Lifecycle

- **JWT access token:** valid for **15 minutes**
- **Refresh token:** valid for **7 days**, stored in database
- On refresh: old token is replaced, expiry extended

## Configuration

`appsettings.json`:
```json
{
  "JWT": {
    "Key": "your-secret-key-min-32-chars",
    "Issuer": "your-issuer",
    "Audience": "your-audience"
  },
  "ConnectionStrings": {
    "Default": "Server=localhost,1433;Database=YourDb;..."
  }
}
```

## How to Run

```bash
dotnet ef database update
dotnet run --project JWT.csproj
```

## Technology

- .NET 8, ASP.NET Core Identity, EF Core, Microsoft.IdentityModel.Tokens
