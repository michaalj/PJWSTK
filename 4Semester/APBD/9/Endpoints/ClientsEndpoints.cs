using WebApplication1.Exceptions;
using WebApplication1.Services;

namespace WebApplication1.Endpoints;

public static class ClientsEndpoints
{
    public static void RegisterClientsEndpoints(this RouteGroupBuilder build)
    {
        var group = build.MapGroup("clients");
        group.MapDelete("{idClient:int}", RemoveClient);
    }

    private static async Task<IResult> RemoveClient(int idClient, IClientService service)
    {
        try
        {
            await service.RemoveClient(idClient);
        }
        catch (NotFoundException exception)
        {
            return Results.NotFound(exception.Message);
        }
        catch (BadRequestException exception)
        {
            return Results.BadRequest(exception.Message);
        }

        return Results.NoContent();
    }
}
