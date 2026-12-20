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
}
