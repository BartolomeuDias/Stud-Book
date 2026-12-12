using StudBook.Domain;

namespace Application.Abstractions;

public interface IHorseRepository
{
    /// <summary>
    /// Активные лошади реестра (без Ancestor). При category == null — все три категории.
    /// Вместе с лошадью загружаются владелец и открытое размещение (LeftOn == null) с местом.
    /// </summary>
    Task<IReadOnlyList<Horse>> ListActiveAsync(
        HorseCategory? category = null,
        CancellationToken cancellationToken = default);

    Task<Horse?> GetByIdAsync(int id, CancellationToken cancellationToken = default);

    Task<Horse?> GetTrackedByIdAsync(int id, CancellationToken cancellationToken = default);

    Task<Horse> AddAsync(Horse horse, CancellationToken cancellationToken = default);

    Task UpdateAsync(Horse horse, CancellationToken cancellationToken = default);
}