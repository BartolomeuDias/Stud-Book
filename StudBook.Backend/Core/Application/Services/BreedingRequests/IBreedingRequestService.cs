using Application.DTOs;

namespace Application.Services.BreedingRequests;

public interface IBreedingRequestService
{
    Task<BreedingRequestDto> CreateAsync(
        int clientId,
        int mareId,
        int stallionId,
        DateOnly periodStart,
        DateOnly periodEnd,
        CancellationToken cancellationToken = default);
}
