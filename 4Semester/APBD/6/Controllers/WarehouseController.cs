using System.Data.SqlClient;
using APBD6.DTOs;
using APBD6.Services;
using Microsoft.AspNetCore.Mvc;

namespace APBD6.Controllers;

[ApiController]
[Route("warehouse")]
public class WarehouseController : ControllerBase
{
    private readonly IDbService _dbService;
    private readonly IConfiguration _configuration;

    public WarehouseController(IDbService dbService, IConfiguration configuration)
    {
        _dbService = dbService;
        _configuration = configuration;
    }
    
    [HttpGet]
    public async Task<IActionResult> GetProductsWarehouse()
    {
        var response = new List<GetProductsWarehouseResponse>();
        
        using var sqlConnection = new SqlConnection(_configuration.GetConnectionString("Default"));
        await sqlConnection.OpenAsync();
        
        var command = new SqlCommand("SELECT * FROM Product_Warehouse", sqlConnection);
        
        using var reader = await command.ExecuteReaderAsync();
        
        while (await reader.ReadAsync())
        {
            response.Add(new GetProductsWarehouseResponse(
                reader.GetInt32(0),
                reader.GetInt32(1),
                reader.GetInt32(2),
                reader.GetInt32(3),
                reader.GetInt32(4),
                reader.GetDouble(5),
                reader.GetDateTime(6)
            ));
        }

        return Ok(response);
    }


    private async Task<SqlConnection> GetConnection()
    {
        var connectionString = _configuration.GetConnectionString("Default");
        var connection = new SqlConnection(connectionString);
        await connection.OpenAsync();
        return connection;
    }

    [HttpPost]
    public async Task<IActionResult> UpdateWarehouse(WarehouseProduct request)
    {
        await using (var sqlConnection = await GetConnection())
        {
            var transaction = await sqlConnection.BeginTransactionAsync();

            if (request.Amount <= 0)
            {
                return BadRequest("Amount must be greater than 0.");
            }

            try
            {
                var productExists = await _dbService.CheckProductExistsAsync(request.IdProduct);
                if (!productExists.HasValue)
                {
                    await transaction.RollbackAsync();
                    return NotFound("Product not found.");
                }

                var warehouseExists = await _dbService.CheckWarehouseExistsAsync(request.IdWarehouse);
                if (!warehouseExists.HasValue)
                {
                    await transaction.RollbackAsync();
                    return NotFound("Warehouse not found.");
                }

                var orderId =
                    await _dbService.CheckOrderExistsAsync(request.IdProduct, request.Amount, request.CreatedAt);
                if (!orderId.HasValue)
                {
                    await transaction.RollbackAsync();
                    return NotFound("Order does not exist or is not valid.");
                }

                var orderNotFulfilled = await _dbService.CheckOrderNotFulfilledAsync(orderId.Value);
                if (!orderNotFulfilled)
                {
                    await transaction.RollbackAsync();
                    return BadRequest("Order has already been fulfilled.");
                }

                var currentDateTime = DateTime.Now;
                await _dbService.UpdateOrderFulfilledAtAsync(orderId.Value, currentDateTime);

                var insertedId = await _dbService.InsertProductWarehouseAsync(request);

                await transaction.CommitAsync();
                return CreatedAtAction(nameof(UpdateWarehouse), new { id = insertedId }, null);
            }
            catch (Exception e)
            {
                await transaction.RollbackAsync();
                throw;
            }
        }
    }
}
