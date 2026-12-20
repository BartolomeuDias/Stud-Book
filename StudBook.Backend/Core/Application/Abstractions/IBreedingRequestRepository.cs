using StudBook.Domain;

namespace Application.Abstractions;

public interface IBreedingRequestRepository
{
    Task<BreedingRequest> AddAsync(
        BreedingRequest request,
        CancellationToken cancellationToken = default);

    /// <summary>
    /// Заявки, новые сверху.
    /// status и clientId == null — без соответствующего фильтра.
    /// </summary>
    Task<IReadOnlyList<BreedingRequest>> ListAsync(
        BreedingRequestStatus? status = null,
        int? clientId = null,
        CancellationToken cancellationToken = default);

    Task<BreedingRequest?> GetByIdAsync(
        int id,
        CancellationToken cancellationToken = default);

    Task<BreedingRequest?> GetTrackedByIdAsync(
        int id,
        CancellationToken cancellationToken = default);

    Task UpdateAsync(
        BreedingRequest request,
        CancellationToken cancellationToken = default);
}
