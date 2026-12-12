using StudBook.Domain;

namespace Application.Abstractions;

public interface IMatingRepository
{
    Task<IReadOnlyList<Mating>> ListByStallionSeasonAsync(
        int stallionId,
        int season,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Mating>> ListInPeriodAsync(
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken = default);

    Task<Mating> AddAsync(Mating mating, CancellationToken cancellationToken = default);
}
