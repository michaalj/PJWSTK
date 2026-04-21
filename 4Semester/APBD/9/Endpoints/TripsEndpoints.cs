using FluentValidation;
using WebApplication1.Exceptions;
using WebApplication1.RequestModels;
using WebApplication1.Services;

namespace WebApplication1.Endpoints;

public static class TripsEndpoints
{
    public static void RegisterTripsEndpoints(this RouteGroupBuilder builder)
    {
        var group = builder.MapGroup("trips");
        group.MapGet("", GetTrips);
        group.MapPost("{idTrip:int}/clients", AssignAClientToTheTrip);
    }

    private static async Task<IResult> GetTrips(ITripService service, CancellationToken cancellationToken)
    {
        return Results.Ok(await service.GetTripsAsync(cancellationToken));
    }

    private static async Task<IResult> AssignAClientToTheTrip(
        int idTrip,
        AssignAClientToTheTripRequestModel requestModel,
        IValidator<AssignAClientToTheTripRequestModel> validator,
        ITripService service, CancellationToken cancellationToken)
    {
        var validate = await validator.ValidateAsync(requestModel, cancellationToken);
        if (!validate.IsValid)
        {
            return Results.BadRequest(validate.ToDictionary());
        }

        try
        {
            await service.AssignAClientToTheTripAsync(idTrip, requestModel, cancellationToken);
            return Results.NoContent();
        }
        catch (NotFoundException e)
        {
            return Results.NotFound(e.Message);
        }
        catch (BadRequestException e)
        {
            return Results.BadRequest(e.Message);
        }
    }
}
