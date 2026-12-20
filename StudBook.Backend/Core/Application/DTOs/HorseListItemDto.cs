using StudBook.Domain;

namespace Application.DTOs;

/// <summary>
/// Краткая карточка лошади для реестра (OW-01).
/// Текущее место — уточнение после демонстрации 2-й итерации: открытое размещение (LeftOn == null).
/// </summary>
public record HorseListItemDto(
    int Id,
    string Name,
    string Category,
    string Sex,
    string Breed,
    string Color,
    string? DateOfBirth,
    string? RegistrationNumber,
    string? OwnerName,
    string? CurrentLocationName,
    string? CurrentLocationType,
    bool IsOnRanch)
{
    public static HorseListItemDto From(Horse h, HorsePlacement? currentPlacement = null)
    {
        var onRanch = currentPlacement is { LeftOn: null };
        return new(
            h.Id,
            h.Name,
            h.Category.ToString(),
            h.Sex.ToString(),
            h.Breed,
            h.Color,
            h.DateOfBirth?.ToString("yyyy-MM-dd"),
            h.RegistrationNumber,
            h.OwnerClient?.Name,
            onRanch ? currentPlacement!.Location?.Name : null,
            onRanch ? currentPlacement!.Location?.Type.ToString() : null,
            onRanch);
    }
}