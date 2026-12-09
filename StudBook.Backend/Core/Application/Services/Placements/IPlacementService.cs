using Application.DTOs;

namespace Application.Services.Placements;

public interface IPlacementService
{
    Task<IReadOnlyList<LocationDto>> ListLocationsAsync(
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<PlacementDto>> ListByHorseAsync(
        int horseId,
        CancellationToken cancellationToken = default);

    Task<PlacementDto?> GetCurrentAsync(
        int horseId,
        CancellationToken cancellationToken = default);

    Task<PlacementDto> RegisterArrivalAsync(
        int horseId,
        int locationId,
        DateOnly arrivedOn,
        string? origin,
        string notes,
        CancellationToken cancellationToken = default);

    Task<PlacementDto> RegisterDepartureAsync(
        int horseId,
        DateOnly leftOn,
        string notes,
        CancellationToken cancellationToken = default);
}