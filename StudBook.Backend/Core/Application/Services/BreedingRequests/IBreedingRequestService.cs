using Application.DTOs;
using StudBook.Domain;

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

    Task<IReadOnlyList<BreedingRequestDto>> ListAsync(
        BreedingRequestStatus? status = null,
        CancellationToken cancellationToken = default);
}
