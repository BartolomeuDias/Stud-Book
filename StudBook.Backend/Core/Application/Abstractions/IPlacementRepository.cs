using StudBook.Domain;

namespace Application.Abstractions;

public interface IPlacementRepository
{
    Task<IReadOnlyList<Location>> ListLocationsAsync(CancellationToken cancellationToken = default);

    Task<Location?> GetLocationByIdAsync(int id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<HorsePlacement>> ListByHorseAsync(
        int horseId,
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