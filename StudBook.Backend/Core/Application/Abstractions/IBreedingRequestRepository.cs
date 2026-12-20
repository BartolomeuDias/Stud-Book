using StudBook.Domain;

namespace Application.Abstractions;

public interface IBreedingRequestRepository
{
    Task<BreedingRequest> AddAsync(
        BreedingRequest request,
        CancellationToken cancellationToken = default);

    /// <summary>Все заявки, новые сверху. status == null — без фильтра.</summary>
    Task<IReadOnlyList<BreedingRequest>> ListAsync(
        BreedingRequestStatus? status = null,
        CancellationToken cancellationToken = default);

    Task<BreedingRequest?> GetTrackedByIdAsync(
        int id,
        CancellationToken cancellationToken = default);

    Task UpdateAsync(
        BreedingRequest request,
        CancellationToken cancellationToken = default);
}
