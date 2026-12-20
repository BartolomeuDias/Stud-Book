using StudBook.Domain;

namespace Application.Abstractions;

public interface IPlacementRepository
{
    Task<IReadOnlyList<Location>> ListLocationsAsync(CancellationToken cancellationToken = default);

    Task<Location?> GetLocationByIdAsync(int id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<HorsePlacement>> ListByHorseAsync(
        int horseId,
        CancellationToken cancellationToken = default);

    /// <summary>
    /// Размещения, чей интервал [ArrivedOn, LeftOn] пересекает период.
    /// Открытое размещение (LeftOn пустой) считается длящимся.
    /// </summary>
    Task<IReadOnlyList<HorsePlacement>> ListOverlappingAsync(
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken = default);

    /// <summary>Все размещения указанных лошадей, включая те, что начались до периода (для «откуда прибыла»).</summary>
    Task<IReadOnlyList<HorsePlacement>> ListByHorseIdsAsync(
        IReadOnlyCollection<int> horseIds,
        CancellationToken cancellationToken = default);

    Task<HorsePlacement?> GetCurrentAsync(
        int horseId,
        CancellationToken cancellationToken = default);

    Task<HorsePlacement> AddAsync(
        HorsePlacement placement,
        CancellationToken cancellationToken = default);

    Task UpdateAsync(
        HorsePlacement placement,
        CancellationToken cancellationToken = default);
}