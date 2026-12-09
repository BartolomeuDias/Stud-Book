using StudBook.Domain;

namespace Application.DTOs;

public record HorseRecordDto(
    int Id,
    int HorseId,
    string Type,
    string RecordedOn,
    string Summary,
    string Notes,
    string? ValidUntil,
    string CreatedAt)
{
    public static HorseRecordDto From(HorseRecord r) => new(
        r.Id,
        r.HorseId,
        r.Type.ToString(),
        r.RecordedOn.ToString("yyyy-MM-dd"),
        r.Summary,
        r.Notes,
        r.ValidUntil?.ToString("yyyy-MM-dd"),
        r.CreatedAt.ToString("O"));
}