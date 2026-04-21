using APBD10.Contexts;
using APBD10.Exceptions;
using APBD10.ResponseModels;
using Microsoft.EntityFrameworkCore;

namespace APBD10.Services;

public interface IAccountsService
{
    Task<GetInformationsAboutAccount> GetAccountByIdAsync(int id);
}

public class AccountsService : IAccountsService
{
    private readonly DatabaseContext _context;

    public AccountsService(DatabaseContext context)
    {
        _context = context;
    }

    public async Task<GetInformationsAboutAccount> GetAccountByIdAsync(int id)
    {
        var account = await _context.Accounts
            .FirstOrDefaultAsync(a => a.AccountId == id);

        if (account == null)
        {
            throw new NotFoundException($"Account with id: {id} does not exist");
        }

        var role = await _context.Roles
            .Where(r => r.RoleId == account.AccountRole)
            .FirstOrDefaultAsync();

        var shoppingCarts = await _context.ShoppingCarts
            .Where(sc => sc.IdAccount == account.AccountId)
            .ToListAsync();

        var productIDs = shoppingCarts.Select(sc => sc.IdProduct).Distinct().ToList();
        var products = await _context.Products
            .Where(p => productIDs.Contains(p.ProductId))
            .ToListAsync();

        var result = new GetInformationsAboutAccount
        {
            FirstName = account.AccountFirstName,
            LastName = account.AccountLastName,
            Email = account.AccountEmail,
            Phone = account.AccountPhone,
            Role = role?.RoleName,
            Cart = shoppingCarts.Select(sc => new GetInformationsAboutAccount.CartProduct
            {
                ProductId = sc.IdProduct,
                ProductName = products.FirstOrDefault(p => p.ProductId == sc.IdProduct)?.ProductName,
                Amount = sc.Amount
            }).ToList()
        };

        return result;
    }
}