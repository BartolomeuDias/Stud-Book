using StudBook.Domain;

namespace Application.DTOs;

public record MatingDto(
    int Id,
    int StallionId,
    int MareId,
    string MareName,
    string ServedOn,
    string Notes)
{
    public static MatingDto From(Mating mating, string? mareName = null) => new(
        mating.Id,
        mating.StallionId,
        mating.MareId,
        mareName ?? mating.Mare?.Name ?? "",
        mating.ServedOn.ToString("yyyy-MM-dd"),
        mating.Notes);
}
