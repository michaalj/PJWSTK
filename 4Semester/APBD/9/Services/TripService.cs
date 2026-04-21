using Microsoft.EntityFrameworkCore;
using WebApplication1.Exceptions;
using WebApplication1.Models;
using WebApplication1.RequestModel;
using WebApplication1.RequestModels;

namespace WebApplication1.Services;

public class TripService(AppDbContext context) : ITripService
{
    public async Task<List<GetTripsResponseModel>> GetTripsAsync(CancellationToken cancellationToken)
    {
        return await context.Trips.Select(trip => new GetTripsResponseModel
            {
                Name = trip.Name,
                Description = trip.Description,
                DateFrom = trip.DateFrom,
                DateTo = trip.DateTo,
                MaxPeople = trip.MaxPeople,
                Countries = trip.IdCountries.Select(country => new CountryDetails
                {
                    Name = country.Name
                }).ToList(),
                Clients = trip.ClientTrips.Select(clientTrip => new ClientDetails
                {
                    FirstName = clientTrip.IdClientNavigation.FirstName,
                    LastName = clientTrip.IdClientNavigation.LastName
                }).ToList()
            }).OrderByDescending(e => e.DateFrom)
            .ToListAsync(cancellationToken);
    }

    public async Task AssignAClientToTheTripAsync(int idTrip, AssignAClientToTheTripRequestModel requestModel, CancellationToken cancellationToken)
    {
        var client = await context.Clients.SingleOrDefaultAsync(e => e.Pesel == requestModel.Pesel, cancellationToken);

        if (client is null)
        {
            client = new Client
            {
                FirstName = requestModel.FirstName,
                LastName = requestModel.LastName,
                Email = requestModel.Email,
                Telephone = requestModel.Telephone,
                Pesel = requestModel.Pesel
            };
            await context.AddAsync(client, cancellationToken);
        }
        else
        {
            var tripAssignment = await context.ClientTrips.SingleOrDefaultAsync(e =>
                e.IdClient == client.IdClient && e.IdTrip == idTrip, cancellationToken);

            if (tripAssignment is not null)
            {
                throw new BadRequestException("Client is already assigned to this trip");
            }
        }

        var trip = await context.Trips.SingleOrDefaultAsync(e => e.IdTrip == idTrip, cancellationToken);
        if (trip is null)
        {
            throw new NotFoundException($"Trip with id:{idTrip} does not exist");
        }

        var clientTrip = new ClientTrip
        {
            // EF Core uses navigation properties to resolve IDs automatically
            // when the client hasn't been saved to DB yet (no generated ID).
            IdClientNavigation = client,
            IdTripNavigation = trip,
            PaymentDate = requestModel.PaymentDate,
            RegisteredAt = DateTime.Now
        };
        await context.ClientTrips.AddAsync(clientTrip, cancellationToken);

        await context.SaveChangesAsync(cancellationToken);
    }
}
