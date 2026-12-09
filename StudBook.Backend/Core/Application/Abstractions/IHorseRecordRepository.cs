using StudBook.Domain;

namespace Application.Abstractions;

public interface IHorseRecordRepository
{
    Task<IReadOnlyList<HorseRecord>> ListByHorseAsync(
        int horseId,
        HorseRecordType? type = null,
        CancellationToken cancellationToken = default);

    Task<HorseRecord> AddAsync(
        HorseRecord record,
        CancellationToken cancellationToken = default);
}