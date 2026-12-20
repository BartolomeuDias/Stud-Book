using Application.DTOs;

namespace Application.Services.CompatibilityRules;

public interface IPairCheckService
{
    Task<PairCheckDto> CheckAsync(
        int stallionId,
        int mareId,
        DateOnly plannedOn,
        CancellationToken cancellationToken = default);
}
