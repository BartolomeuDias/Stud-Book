using Application.Abstractions;
using Microsoft.EntityFrameworkCore;
using StudBook.Domain;

namespace Infrastructure.Persistence;

public class HorseRecordRepository(StudBookDbContext db) : IHorseRecordRepository
{
    public async Task<IReadOnlyList<HorseRecord>> ListByHorseAsync(
        int horseId,
        HorseRecordType? type = null,
        CancellationToken cancellationToken = default)
    {
        var query = db.HorseRecords
            .AsNoTracking()
            .Where(r => r.HorseId == horseId);

        if (type.HasValue)
            query = query.Where(r => r.Type == type.Value);

        return await query
            .OrderByDescending(r => r.RecordedOn)
            .ThenByDescending(r => r.Id)
            .ToListAsync(cancellationToken);
    }

    public async Task<HorseRecord> AddAsync(
        HorseRecord record,
        CancellationToken cancellationToken = default)
    {
        db.HorseRecords.Add(record);
        await db.SaveChangesAsync(cancellationToken);
        return record;
    }
}