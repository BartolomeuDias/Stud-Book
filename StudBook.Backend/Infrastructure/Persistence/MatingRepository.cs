using Application.Abstractions;
using Microsoft.EntityFrameworkCore;
using StudBook.Domain;

namespace Infrastructure.Persistence;

public class MatingRepository(StudBookDbContext db) : IMatingRepository
{
    public async Task<IReadOnlyList<Mating>> ListByStallionSeasonAsync(
        int stallionId,
        int season,
        CancellationToken cancellationToken = default)
    {
        var from = new DateOnly(season, 1, 1);
        var to = new DateOnly(season, 12, 31);

        return await db.Matings
            .AsNoTracking()
            .Include(m => m.Mare)
            .Where(m => m.StallionId == stallionId && m.ServedOn >= from && m.ServedOn <= to)
            .OrderBy(m => m.ServedOn)
            .ThenBy(m => m.Id)
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<Mating>> ListInPeriodAsync(
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken = default) =>
        await db.Matings
            .AsNoTracking()
            .Include(m => m.Stallion)
            .Include(m => m.Mare)
            .Where(m => m.ServedOn >= from && m.ServedOn <= to)
            .OrderBy(m => m.ServedOn)
            .ThenBy(m => m.Id)
            .ToListAsync(cancellationToken);

    public async Task<Mating> AddAsync(Mating mating, CancellationToken cancellationToken = default)
    {
        db.Matings.Add(mating);
        await db.SaveChangesAsync(cancellationToken);
        return mating;
    }
}
