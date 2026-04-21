using System.Data;
using System.Data.SqlClient;

namespace APBD6.Services;

public interface IDbService
{
    Task<int?> CheckProductExistsAsync(int productId);
    Task<int?> CheckWarehouseExistsAsync(int warehouseId);
    Task<int?> CheckOrderExistsAsync(int productId, int amount, DateTime createdAt);
    Task<bool> CheckOrderNotFulfilledAsync(int orderId);
    Task UpdateOrderFulfilledAtAsync(int orderId, DateTime createdAt);
    Task<int> InsertProductWarehouseAsync(WarehouseProduct productWarehouseProduct);
 
}

public class DbService : IDbService
{
    private IConfiguration _configuration;
    public DbService(IConfiguration configuration)
    {
        _configuration = configuration;
    }
    
    private async Task<SqlConnection> GetConnection()
    {
        var connection = new SqlConnection(_configuration.GetConnectionString("Default"));
        await connection.OpenAsync();
        return connection;
    }
    
    public async Task<int?> CheckProductExistsAsync(int productId)
    {
        await using var connection = await GetConnection();
        var command = new SqlCommand("SELECT IdProduct FROM Product WHERE IdProduct = @productId", connection);
        command.Parameters.AddWithValue("@productId", productId);
        var result = await command.ExecuteScalarAsync();
        return result as int?;
    }


    public async Task<int?> CheckWarehouseExistsAsync(int warehouseId)
    {
        await using var connection = await GetConnection();
        var command = new SqlCommand("SELECT IdWarehouse FROM Warehouse WHERE IdWarehouse = @warehouseId", connection);
        command.Parameters.AddWithValue("@warehouseId", warehouseId);
        var result = await command.ExecuteScalarAsync();
        return result as int?;
    }
    
    public async Task<int?> CheckOrderExistsAsync(int productId, int amount, DateTime createdAt)
    {
        await using var connection = await GetConnection();
        var command = new SqlCommand(@"SELECT TOP 1 o.IdOrder FROM [Order] o
        LEFT JOIN Product_Warehouse pw ON o.IdOrder = pw.IdOrder
        WHERE o.IdProduct = @productId AND o.Amount = @amount 
        AND pw.IdProductWarehouse IS NULL AND o.CreatedAt < @createdAt", connection);
        
        command.Parameters.AddWithValue("@productId", productId);
        command.Parameters.AddWithValue("@amount", amount);
        command.Parameters.AddWithValue("@createdAt", createdAt);
        
        var result = await command.ExecuteScalarAsync();
        return result as int?;
    }
    
    public async Task<bool> CheckOrderNotFulfilledAsync(int orderId)
    {
        await using var connection = await GetConnection();
        var command = new SqlCommand("SELECT IdOrder FROM Product_Warehouse WHERE IdOrder = @orderId", connection);
        command.Parameters.AddWithValue("@orderId", orderId);
        var result = await command.ExecuteScalarAsync();
        return result == null;
    }


    public async Task UpdateOrderFulfilledAtAsync(int orderId, DateTime createdAt)
    {
        await using var connection = await GetConnection();
        var command = new SqlCommand("UPDATE [Order] SET FulfilledAt = @fullfilledAt WHERE IdOrder = @orderId", connection);
        command.Parameters.AddWithValue("@fullfilledAt", createdAt);
        command.Parameters.AddWithValue("@orderId", orderId);
        await command.ExecuteNonQueryAsync();
    }
    
    public async Task<int> InsertProductWarehouseAsync(WarehouseProduct productWarehouseProduct)
    {
        await using var connection = await GetConnection();
        var command = new SqlCommand("AddProductToWarehouse", connection)
        {
            CommandType = CommandType.StoredProcedure
        };
        command.Parameters.AddWithValue("@IdProduct", productWarehouseProduct.IdProduct);
        command.Parameters.AddWithValue("@IdWarehouse", productWarehouseProduct.IdWarehouse);
        command.Parameters.AddWithValue("@Amount", productWarehouseProduct.Amount);
        command.Parameters.AddWithValue("@CreatedAt", productWarehouseProduct.CreatedAt);

        var returnParameter = command.Parameters.Add("@ReturnVal", SqlDbType.Int);
        returnParameter.Direction = ParameterDirection.ReturnValue;

        await command.ExecuteNonQueryAsync();
        return (int)returnParameter.Value;
    }
    
}