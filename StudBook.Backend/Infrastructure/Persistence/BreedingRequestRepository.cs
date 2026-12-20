using Application.Abstractions;
using StudBook.Domain;

namespace Infrastructure.Persistence;

public class BreedingRequestRepository(StudBookDbContext db) : IBreedingRequestRepository
{
    public async Task<BreedingRequest> AddAsync(
        BreedingRequest request,
        CancellationToken cancellationToken = default)
    {
        db.BreedingRequests.Add(request);
        await db.SaveChangesAsync(cancellationToken);
        return request;
    }
}
