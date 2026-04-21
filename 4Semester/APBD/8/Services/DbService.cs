using System.Data.SqlClient;
using WebApplication4.DTOs;

namespace WebApplication4.Services;

public interface IDbService
{
    Task<GetOrderUserDto> GetUserOrderAsync(int userId, int orderId);
}

public class DbService : IDbService
{
    private readonly IConfiguration _configuration;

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

    public async Task<GetOrderUserDto> GetUserOrderAsync(int userId, int orderId)
    {
        var items = new List<ItemDto>();
        decimal totalPrice = 0;
        int totalLoyaltyPoints = 0;
        DateTime orderDate = DateTime.MinValue;

        using var connection = await GetConnection();
        var command = new SqlCommand(@"
            SELECT i.Id, i.name, i.price, i.loyalty_points, oi.amount, o.date
            FROM Orders_Items oi
            JOIN Items i ON oi.FK_item = i.Id
            JOIN Orders o ON oi.FK_order = o.Id
            WHERE oi.FK_order = @orderId AND o.FK_user = @userId", connection);

        command.Parameters.AddWithValue("@orderId", orderId);
        command.Parameters.AddWithValue("@userId", userId);

        using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            var itemId = reader.GetInt32(0);
            var name = reader.GetString(1);
            var pricePerUnit = reader.GetDecimal(2);
            var loyaltyPointsPerUnit = reader.GetInt32(3);
            var amount = reader.GetInt32(4);
            orderDate = reader.GetDateTime(5);

            totalPrice += pricePerUnit * amount;
            totalLoyaltyPoints += loyaltyPointsPerUnit * amount;

            items.Add(new ItemDto
            {
                ItemId = itemId,
                Name = name,
                PricePerUnit = pricePerUnit,
                LoyaltyPointsPerUnit = loyaltyPointsPerUnit,
                Amount = amount
            });
        }

        return new GetOrderUserDto
        {
            OrderId = orderId,
            Items = items,
            Price = totalPrice,
            LoyaltyPoints = totalLoyaltyPoints,
            Date = orderDate
        };
    }
}
