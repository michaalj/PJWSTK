# Exercise 6 – Warehouse Product Management with Transactions

**Topic:** Async/await, SQL transactions, stored procedures, service layer

## Description

A warehouse management API that adds products to a warehouse using SQL transactions. Validates each step against the database and calls a stored procedure to finalize the insert.

## Project Structure

```
6/
├── Controllers/
│   └── WarehouseController.cs  # GET products, POST warehouse update
├── Services/
│   └── DbService.cs            # All database operations
├── DTOs/
│   └── GetProductsWarehouseResponseDTO.cs
├── WarehouseProduct.cs          # Request model
└── Program.cs
```

## Endpoints

| Method | Route | Description |
|--------|-------|-------------|
| GET | `/warehouse` | List all product-warehouse records |
| POST | `/warehouse` | Process a warehouse product update |

## POST Validation Flow

1. `Amount` must be > 0
2. Product must exist (`Product` table)
3. Warehouse must exist (`Warehouse` table)
4. Matching unfulfilled order must exist (`Order` table)
5. Order must not already be fulfilled (`Product_Warehouse` table)
6. Update `FulfilledAt` on the order
7. Call stored procedure `AddProductToWarehouse` (transactional)

Full rollback on any failure.

## Stored Procedure

```sql
-- Called as the final step:
EXEC AddProductToWarehouse
    @IdProduct, @IdWarehouse, @Amount, @CreatedAt
```

## Technology

- .NET 8, ASP.NET Core, System.Data.SqlClient, async/await
