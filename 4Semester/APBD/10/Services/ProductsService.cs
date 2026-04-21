using APBD10.Contexts;
using APBD10.Exceptions;
using APBD10.Models;
using APBD10.ResponseModels;

namespace APBD10.Services;

public interface IProductsService
{
    Task AddProductAsync(CreateProductRequest request);
}

public class ProductsService : IProductsService
{
    private readonly DatabaseContext _context;

    public ProductsService(DatabaseContext context)
    {
        _context = context;
    }

    public async Task AddProductAsync(CreateProductRequest request)
    {
        var product = new Product
        {
            ProductName = request.ProductName,
            ProductWeight = request.ProductWeight,
            ProductWidth = request.ProductWidth,
            ProductHeight = request.ProductHeight,
            ProductDepth = request.ProductDepth,
            Categories = new List<Category>()
        };
        
        foreach (var categoryId in request.ProductCategories)
        {
            var category = await _context.Categories.FindAsync(categoryId);
            if (category == null)
            {
                throw new NotFoundException($"Category with id: {categoryId} does not exist");
            }
            product.Categories.Add(category);
        }

        try
        {
            _context.Products.Add(product);
            await _context.SaveChangesAsync();
        }
        catch (ProductCreationException ex)
        {
            throw new ProductCreationException(ex.Message);
        }
    }
}