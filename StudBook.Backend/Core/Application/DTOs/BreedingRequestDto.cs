using StudBook.Domain;

namespace Application.DTOs;

/// <summary>Заявка на случку (CL-01, CL-02, CL-05, CL-06, OW-16, OW-17).</summary>
public record BreedingRequestDto(
    int Id,
    int ClientId,
    string ClientName,
    int MareId,
    string MareName,
    int StallionId,
    string StallionName,
    string PeriodStart,
    string PeriodEnd,
    string Status,
    string CreatedAt,
    string? DecidedAt,
    string? RuleCode,
    string? DenialReason)
{
    public static BreedingRequestDto From(BreedingRequest request) =>
        new(
            request.Id,
            request.ClientId,
            request.Client?.Name ?? "",
            request.MareId,
            request.Mare?.Name ?? "",
            request.StallionId,
            request.Stallion?.Name ?? "",
            request.PeriodStart.ToString("yyyy-MM-dd"),
            request.PeriodEnd.ToString("yyyy-MM-dd"),
            request.Status.ToString(),
            request.CreatedAt.ToString("O"),
            request.DecidedAt?.ToString("O"),
            string.IsNullOrWhiteSpace(request.RuleCode) ? null : request.RuleCode,
            string.IsNullOrWhiteSpace(request.DenialReason) ? null : request.DenialReason);
}
