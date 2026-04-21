# Exercise 10 – E-Commerce Shopping Cart System

**Topic:** EF Core (code-first), migrations, entity relationships, service layer

## Description

A shopping cart API with accounts, products, categories, and cart management. Uses EF Core with migrations for schema management. Demonstrates many-to-many relationships and role-based account models.

## Project Structure

```
10/
├── Controllers/
│   ├── AccountsController.cs
│   └── ProductsController.cs
├── Services/
│   ├── IAccountsService.cs / AccountsService.cs
│   └── IProductsService.cs / ProductsService.cs
├── Models/
│   ├── Account.cs          # User account with Role FK
│   ├── Product.cs          # Product with dimensions (many-to-many Category)
│   ├── Category.cs
│   ├── Role.cs             # Seeded: Admin, User
│   └── ShoppingCart.cs     # Account-Product junction with quantity
├── Contexts/
│   └── DatabaseContext.cs  # EF Core DbContext with seed data
├── DTOs/
│   ├── CreateProductRequest.cs
│   └── GetInformationsAboutAccount.cs
├── Exceptions/
│   ├── NotFoundException.cs
│   └── ProductCreationException.cs
├── Migrations/             # EF Core migration history
└── Program.cs
```

## Key Models

- **Account:** name, email, 9-digit phone, FK to Role
- **Product:** name, weight, dimensions (width/height/depth), many-to-many Category
- **ShoppingCart:** Account + Product + Quantity

## Configuration

Set the SQL Server connection string in `appsettings.json`.

```bash
dotnet ef database update  # Apply migrations
dotnet run
```

## Technology

- .NET 8, ASP.NET Core, EF Core 8 (code-first), SQL Server
