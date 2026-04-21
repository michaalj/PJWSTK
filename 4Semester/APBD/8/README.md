# Exercise 8 – User Orders API

**Topic:** ASP.NET Core Web API, raw SQL queries, multi-table joins

## Description

A REST API that retrieves order details for a specific user by joining multiple database tables. Returns itemized order data with pricing and loyalty points.

## Project Structure

```
8/
├── Controllers/
│   └── UsersController.cs  # GET user order endpoint
├── Services/
│   └── DbService.cs        # SQL query with multi-table join
├── DTOs/
│   ├── GetOrderUserDto.cs  # Response: order with items
│   └── ItemDto.cs          # Individual item details
└── Program.cs
```

## Endpoint

| Method | Route | Description |
|--------|-------|-------------|
| GET | `/api/users/{id_order}?id_user={id_user}` | Get order details for a user |

## Response Structure

```json
{
  "orderId": 1,
  "items": [
    {
      "itemId": 1,
      "name": "Product A",
      "pricePerUnit": 29.99,
      "loyaltyPointsPerUnit": 5,
      "amount": 2
    }
  ],
  "price": 59.98,
  "loyaltyPoints": 10,
  "date": "2024-01-15T00:00:00"
}
```

## Database Schema Expected

- `Orders` — order header (id, date, FK_user)
- `Orders_Items` — order lines (FK_order, FK_item, amount)
- `Items` — item catalog (id, name, price, loyalty_points)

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

- .NET 8, ASP.NET Core, System.Data.SqlClient
