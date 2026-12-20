using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.BreedingRequests;

public class BreedingRequestService(
    IBreedingRequestRepository requests,
    IClientRepository clients,
    IHorseRepository horses) : IBreedingRequestService
{
    public async Task<BreedingRequestDto> CreateAsync(
        int clientId,
        int mareId,
        int stallionId,
        DateOnly periodStart,
        DateOnly periodEnd,
        CancellationToken cancellationToken = default)
    {
        if (periodEnd < periodStart)
            throw new ArgumentException("Конец периода не может быть раньше начала.");

        var client = await clients.GetByIdAsync(clientId, cancellationToken)
            ?? throw new KeyNotFoundException($"Клиент id={clientId} не найден.");

        var mare = await horses.GetByIdAsync(mareId, cancellationToken)
            ?? throw new KeyNotFoundException($"Лошадь id={mareId} не найдена.");
        var stallion = await horses.GetByIdAsync(stallionId, cancellationToken)
            ?? throw new KeyNotFoundException($"Лошадь id={stallionId} не найдена.");

        if (!mare.IsActive || mare.Sex != HorseSex.Mare)
            throw new ArgumentException("В заявке нужна активная кобыла.");

        if (mare.OwnerClientId != client.Id)
            throw new ArgumentException("Кобыла должна принадлежать этому клиенту.");

        if (!stallion.IsActive
            || stallion.Sex != HorseSex.Stallion
            || stallion.Category is not (HorseCategory.OwnStallion or HorseCategory.ManagedStallion))
        {
            throw new ArgumentException(
                "В заявке нужен жеребец ранчо (OwnStallion или ManagedStallion).");
        }

        var created = await requests.AddAsync(
            new BreedingRequest
            {
                ClientId = client.Id,
                MareId = mare.Id,
                StallionId = stallion.Id,
                PeriodStart = periodStart,
                PeriodEnd = periodEnd,
                Status = BreedingRequestStatus.Pending,
                CreatedAt = DateTime.UtcNow
            },
            cancellationToken);

        created.Client = client;
        created.Mare = mare;
        created.Stallion = stallion;
        return BreedingRequestDto.From(created);
    }

    public async Task<IReadOnlyList<BreedingRequestDto>> ListAsync(
        BreedingRequestStatus? status = null,
        CancellationToken cancellationToken = default)
    {
        var list = await requests.ListAsync(status, cancellationToken);
        return list.Select(BreedingRequestDto.From).ToList();
    }
}
