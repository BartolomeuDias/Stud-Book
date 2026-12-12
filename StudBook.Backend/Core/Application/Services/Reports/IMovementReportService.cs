using Application.DTOs;

namespace Application.Services.Reports;

public interface IMovementReportService
{
    Task<MovementContactReportDto> GetAsync(
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken = default);
}
