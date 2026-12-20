using StudBook.Domain;

namespace Application.Abstractions;

public interface IBreedingRequestRepository
{
    Task<BreedingRequest> AddAsync(
        BreedingRequest request,
        CancellationToken cancellationToken = default);
}
