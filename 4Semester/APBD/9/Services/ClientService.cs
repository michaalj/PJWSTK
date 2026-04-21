using Microsoft.EntityFrameworkCore;
using WebApplication1.Exceptions;
using WebApplication1.Models;

namespace WebApplication1.Services;

public class ClientService(AppDbContext dbContext) : IClientService
{
    public async Task RemoveClient(int idClient)
    {
        var assignedTrips = await dbContext.ClientTrips.Where(e => e.IdClient == idClient).ToListAsync();

        if (assignedTrips.Count != 0)
        {
            throw new BadRequestException($"Cannot remove client with id:{idClient} because they are assigned to one or more trips");
        }

        var affectedRows = await dbContext.Clients.Where(e => e.IdClient == idClient).ExecuteDeleteAsync();
        await dbContext.SaveChangesAsync();

        if (affectedRows == 0)
        {
            throw new NotFoundException($"Client with id:{idClient} does not exist");
        }
    }
}
