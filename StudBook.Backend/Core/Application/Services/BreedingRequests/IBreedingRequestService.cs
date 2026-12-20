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
        int? clientId = null,
        CancellationToken cancellationToken = default);

    Task<BreedingRequestDto?> GetAsync(
        int id,
        int? clientId = null,
        CancellationToken cancellationToken = default);

    Task<BreedingRequestDto> AcceptAsync(
        int id,
        CancellationToken cancellationToken = default);

    Task<BreedingRequestDto> RejectAsync(
        int id,
        string? reason,
        CancellationToken cancellationToken = default);
}
