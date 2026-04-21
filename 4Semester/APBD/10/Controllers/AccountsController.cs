using APBD10.Exceptions;
using APBD10.ResponseModels;
using APBD10.Services;
using Microsoft.AspNetCore.Mvc;

namespace APBD10.Controllers;

[Route("api/accounts")]
[ApiController]
public class AccountsController : ControllerBase
{
    private readonly IAccountsService _accountsService;

    public AccountsController(IAccountsService accountsService)
    {
        _accountsService = accountsService;
    }

    [HttpGet("{accountId:int}")]
    public async Task<ActionResult<GetInformationsAboutAccount>> GetAccountById(int accountId)
    {
        try
        {
            var account = await _accountsService.GetAccountByIdAsync(accountId);
            return Ok(account);
        }
        catch (NotFoundException ex)
        {
            return NotFound(ex.Message);
        }
    }
}