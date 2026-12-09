using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.Placements;

public class PlacementService(
    IPlacementRepository placements,
    IHorseRepository horses) : IPlacementService
{
    public async Task<IReadOnlyList<LocationDto>> ListLocationsAsync(
        CancellationToken cancellationToken = default)
    {
        var list = await placements.ListLocationsAsync(cancellationToken);
        return list.Select(LocationDto.From).ToList();
    }

    public async Task<IReadOnlyList<PlacementDto>> ListByHorseAsync(
        int horseId,
        CancellationToken cancellationToken = default)
    {
        await EnsureHorseExistsAsync(horseId, cancellationToken);
        var list = await placements.ListByHorseAsync(horseId, cancellationToken);
        return list.Select(PlacementDto.From).ToList();
    }

    public async Task<PlacementDto?> GetCurrentAsync(
        int horseId,
        CancellationToken cancellationToken = default)
    {
        await EnsureHorseExistsAsync(horseId, cancellationToken);
        var current = await placements.GetCurrentAsync(horseId, cancellationToken);
        return current is null ? null : PlacementDto.From(current);
    }

    public async Task<PlacementDto> RegisterArrivalAsync(
        int horseId,
        int locationId,
        DateOnly arrivedOn,
        string? origin,
        string notes,
        CancellationToken cancellationToken = default)
    {
        await EnsureHorseExistsAsync(horseId, cancellationToken);

        var location = await placements.GetLocationByIdAsync(locationId, cancellationToken)
            ?? throw new ArgumentException($"Место id={locationId} не найдено.");

        var current = await placements.GetCurrentAsync(horseId, cancellationToken);
        if (current is not null)
            throw new ArgumentException(
                "У лошади уже есть открытое размещение. Сначала зарегистрируйте отъезд.");

        origin = string.IsNullOrWhiteSpace(origin) ? null : origin.Trim();
        notes = (notes ?? "").Trim();

        var entity = new HorsePlacement
        {
            HorseId = horseId,
            LocationId = location.Id,
            ArrivedOn = arrivedOn,
            LeftOn = null,
            Origin = origin,
            Notes = notes
        };

        await placements.AddAsync(entity, cancellationToken);

        // перечитать с Location для DTO
        var created = (await placements.ListByHorseAsync(horseId, cancellationToken))
            .First(p => p.Id == entity.Id);
        return PlacementDto.From(created);
    }

    public async Task<PlacementDto> RegisterDepartureAsync(
        int horseId,
        DateOnly leftOn,
        string notes,
        CancellationToken cancellationToken = default)
    {
        await EnsureHorseExistsAsync(horseId, cancellationToken);

        var current = await placements.GetCurrentAsync(horseId, cancellationToken)
            ?? throw new ArgumentException(
                "Нет открытого размещения: лошадь уже не числится на ранчо.");

        if (leftOn < current.ArrivedOn)
            throw new ArgumentException(
                "Дата отъезда не может быть раньше даты прибытия.");

        current.LeftOn = leftOn;
        if (!string.IsNullOrWhiteSpace(notes))
        {
            var extra = notes.Trim();
            current.Notes = string.IsNullOrEmpty(current.Notes)
                ? extra
                : current.Notes + " | " + extra;
        }

        await placements.UpdateAsync(current, cancellationToken);
        return PlacementDto.From(current);
    }

    private async Task EnsureHorseExistsAsync(int horseId, CancellationToken cancellationToken)
    {
        var horse = await horses.GetByIdAsync(horseId, cancellationToken);
        if (horse is null)
            throw new KeyNotFoundException($"Лошадь id={horseId} не найдена.");
    }
}