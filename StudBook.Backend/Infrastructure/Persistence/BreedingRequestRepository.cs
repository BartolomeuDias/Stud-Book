using Application.Abstractions;
using Microsoft.EntityFrameworkCore;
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

    public async Task<IReadOnlyList<BreedingRequest>> ListAsync(
        BreedingRequestStatus? status = null,
        int? clientId = null,
        CancellationToken cancellationToken = default)
    {
        var query = db.BreedingRequests
            .AsNoTracking()
            .Include(r => r.Client)
            .Include(r => r.Mare)
            .Include(r => r.Stallion)
            .AsQueryable();

        if (status.HasValue)
            query = query.Where(r => r.Status == status.Value);

        if (clientId.HasValue)
            query = query.Where(r => r.ClientId == clientId.Value);

        return await query
            .OrderByDescending(r => r.CreatedAt)
            .ThenByDescending(r => r.Id)
            .ToListAsync(cancellationToken);
    }

    public Task<BreedingRequest?> GetByIdAsync(
        int id,
        CancellationToken cancellationToken = default) =>
        db.BreedingRequests
            .AsNoTracking()
            .Include(r => r.Client)
            .Include(r => r.Mare)
            .Include(r => r.Stallion)
            .FirstOrDefaultAsync(r => r.Id == id, cancellationToken);

    public Task<BreedingRequest?> GetTrackedByIdAsync(
        int id,
        CancellationToken cancellationToken = default) =>
        db.BreedingRequests
            .Include(r => r.Client)
            .Include(r => r.Mare)
            .Include(r => r.Stallion)
            .FirstOrDefaultAsync(r => r.Id == id, cancellationToken);

    public Task UpdateAsync(
        BreedingRequest request,
        CancellationToken cancellationToken = default) =>
        db.SaveChangesAsync(cancellationToken);
}
