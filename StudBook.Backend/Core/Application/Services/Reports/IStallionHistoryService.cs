using Application.DTOs;

namespace Application.Services.Reports;

public interface IStallionHistoryService
{
    /// <summary>Справка за сезон. null — лошадь не найдена.</summary>
    Task<StallionHistoryDto?> GetAsync(
        int stallionId,
        int season,
        CancellationToken cancellationToken = default);

    Task<MatingDto> RegisterMatingAsync(
        int stallionId,
        int mareId,
        DateOnly servedOn,
        string notes,
        CancellationToken cancellationToken = default);
}
