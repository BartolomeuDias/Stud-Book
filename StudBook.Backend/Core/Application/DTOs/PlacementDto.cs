using StudBook.Domain;

namespace Application.DTOs;

public record PlacementDto(
    int Id,
    int HorseId,
    int LocationId,
    string LocationName,
    string LocationType,
    string ArrivedOn,
    string? LeftOn,
    string? Origin,
    string Notes,
    bool IsCurrent)
{
    public static PlacementDto From(HorsePlacement p) => new(
        p.Id,
        p.HorseId,
        p.LocationId,
        p.Location?.Name ?? "",
        p.Location?.Type.ToString() ?? "",
        p.ArrivedOn.ToString("yyyy-MM-dd"),
        p.LeftOn?.ToString("yyyy-MM-dd"),
        p.Origin,
        p.Notes,
        p.LeftOn is null);
}