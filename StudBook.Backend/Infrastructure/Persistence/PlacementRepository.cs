using Application.Abstractions;
using Microsoft.EntityFrameworkCore;
using StudBook.Domain;

namespace Infrastructure.Persistence;

public class PlacementRepository(StudBookDbContext db) : IPlacementRepository
{
    public async Task<IReadOnlyList<Location>> ListLocationsAsync(
        CancellationToken cancellationToken = default) =>
        await db.Locations
            .AsNoTracking()
            .OrderBy(l => l.Type)
            .ThenBy(l => l.Name)
            .ToListAsync(cancellationToken);

    public Task<Location?> GetLocationByIdAsync(
        int id,
        CancellationToken cancellationToken = default) =>
        db.Locations.AsNoTracking()
            .FirstOrDefaultAsync(l => l.Id == id, cancellationToken);

    public async Task<IReadOnlyList<HorsePlacement>> ListByHorseAsync(
        int horseId,
        CancellationToken cancellationToken = default) =>
        await db.HorsePlacements
            .AsNoTracking()
            .Include(p => p.Location)
            .Where(p => p.HorseId == horseId)
            .OrderByDescending(p => p.ArrivedOn)
            .ThenByDescending(p => p.Id)
            .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<HorsePlacement>> ListOverlappingAsync(
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken = default) =>
        await db.HorsePlacements
            .AsNoTracking()
            .Include(p => p.Horse)
            .Include(p => p.Location)
            .Where(p => p.ArrivedOn <= to && (p.LeftOn == null || p.LeftOn >= from))
            .OrderBy(p => p.ArrivedOn)
            .ThenBy(p => p.Id)
            .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<HorsePlacement>> ListByHorseIdsAsync(
        IReadOnlyCollection<int> horseIds,
        CancellationToken cancellationToken = default)
    {
        if (horseIds.Count == 0)
            return [];

        return await db.HorsePlacements
            .AsNoTracking()
            .Include(p => p.Horse)
            .Include(p => p.Location)
            .Where(p => horseIds.Contains(p.HorseId))
            .OrderBy(p => p.HorseId)
            .ThenBy(p => p.ArrivedOn)
            .ThenBy(p => p.Id)
            .ToListAsync(cancellationToken);
    }

    public Task<HorsePlacement?> GetCurrentAsync(
        int horseId,
        CancellationToken cancellationToken = default) =>
        db.HorsePlacements
            .Include(p => p.Location)
            .Where(p => p.HorseId == horseId && p.LeftOn == null)
            .OrderByDescending(p => p.ArrivedOn)
            .ThenByDescending(p => p.Id)
            .FirstOrDefaultAsync(cancellationToken);

    public async Task<HorsePlacement> AddAsync(
        HorsePlacement placement,
        CancellationToken cancellationToken = default)
    {
        db.HorsePlacements.Add(placement);
        await db.SaveChangesAsync(cancellationToken);
        return placement;
    }

    public async Task UpdateAsync(
        HorsePlacement placement,
        CancellationToken cancellationToken = default)
    {
        await db.SaveChangesAsync(cancellationToken);
    }
}