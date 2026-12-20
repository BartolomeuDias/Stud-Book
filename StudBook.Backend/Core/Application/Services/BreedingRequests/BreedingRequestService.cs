using Application.Abstractions;
using Application.DTOs;
using Application.Services.CompatibilityRules;
using StudBook.Domain;

namespace Application.Services.BreedingRequests;

public class BreedingRequestService(
    IBreedingRequestRepository requests,
    IClientRepository clients,
    IHorseRepository horses,
    IPairCheckService pairCheck) : IBreedingRequestService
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
        int? clientId = null,
        CancellationToken cancellationToken = default)
    {
        if (clientId.HasValue)
        {
            _ = await clients.GetByIdAsync(clientId.Value, cancellationToken)
                ?? throw new KeyNotFoundException($"Клиент id={clientId.Value} не найден.");
        }

        var list = await requests.ListAsync(status, clientId, cancellationToken);
        return list.Select(BreedingRequestDto.From).ToList();
    }

    public async Task<BreedingRequestDto?> GetAsync(
        int id,
        int? clientId = null,
        CancellationToken cancellationToken = default)
    {
        var request = await requests.GetByIdAsync(id, cancellationToken);
        if (request is null)
            return null;

        // Клиент видит только свою заявку. Чужая для него не существует.
        if (clientId.HasValue && request.ClientId != clientId.Value)
            return null;

        return BreedingRequestDto.From(request);
    }

    public async Task<BreedingRequestDto> AcceptAsync(
        int id,
        CancellationToken cancellationToken = default)
    {
        var request = await LoadPendingAsync(id, cancellationToken);
        var check = await CheckPairAsync(request, cancellationToken);
        if (!check.Allowed)
        {
            throw new PairDeniedException(
                check.RuleCode ?? "",
                check.Reason ?? "Пара не проходит проверку.");
        }

        request.Status = BreedingRequestStatus.Accepted;
        request.DecidedAt = DateTime.UtcNow;
        request.RuleCode = null;
        request.DenialReason = null;
        await requests.UpdateAsync(request, cancellationToken);
        return BreedingRequestDto.From(request);
    }

    public async Task<BreedingRequestDto> RejectAsync(
        int id,
        string? reason,
        CancellationToken cancellationToken = default)
    {
        var request = await LoadPendingAsync(id, cancellationToken);
        var check = await CheckPairAsync(request, cancellationToken);
        var text = (reason ?? "").Trim();

        if (string.IsNullOrEmpty(text))
        {
            if (check.Allowed)
                throw new ArgumentException("Укажите причину отказа.");
            text = check.Reason ?? "Пара не проходит проверку.";
        }

        request.Status = BreedingRequestStatus.Rejected;
        request.DecidedAt = DateTime.UtcNow;
        request.DenialReason = text;
        request.RuleCode = check.Allowed ? null : check.RuleCode;
        await requests.UpdateAsync(request, cancellationToken);
        return BreedingRequestDto.From(request);
    }

    private async Task<BreedingRequest> LoadPendingAsync(
        int id,
        CancellationToken cancellationToken)
    {
        var request = await requests.GetTrackedByIdAsync(id, cancellationToken)
            ?? throw new KeyNotFoundException($"Заявка id={id} не найдена.");

        if (request.Status != BreedingRequestStatus.Pending)
            throw new ArgumentException("Решение можно принять только по заявке Pending.");

        return request;
    }

    /// <summary>Проверка пары на начало желаемого периода заявки.</summary>
    private Task<PairCheckDto> CheckPairAsync(
        BreedingRequest request,
        CancellationToken cancellationToken) =>
        pairCheck.CheckAsync(
            request.StallionId,
            request.MareId,
            request.PeriodStart,
            cancellationToken);
}
