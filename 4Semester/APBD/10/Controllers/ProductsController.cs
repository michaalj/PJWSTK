using APBD10.Exceptions;
using APBD10.ResponseModels;
using APBD10.Services;
using Microsoft.AspNetCore.Mvc;

namespace APBD10.Controllers;

[Route("api/products")]
[ApiController]
public class ProductsController : ControllerBase
{
    private readonly IProductsService _productsService;

    public ProductsController(IProductsService productsService)
    {
        _productsService = productsService;
    }

    [HttpPost]
    public async Task<IActionResult> AddProduct([FromBody] CreateProductRequest request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            await _productsService.AddProductAsync(request);
            return Ok();
        }
        catch (ProductCreationException ex)
        {
            return StatusCode(500, $"Exception during product creation");
        }
    }
}