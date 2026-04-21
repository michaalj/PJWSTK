using Microsoft.AspNetCore.Mvc;

namespace WebApplication4.Controller;


[ApiController]
[Route("api/[controller]")]
public class UsersController
{
    private readonly IDbService _dbService;

    public UsersController(IDbService dbService)
    {
        _dbService = dbService;
    }

    [HttpGet("{id_order}")]
    public async Task<IActionResult> GetUserOrder(int id_user, int id_order)
    {
        var order = await _dbService.GetUserOrderAsync(id_user, id_order);
        if (order == null)
        {
            return NotFound();
        }

        return Ok(order);
    }
}