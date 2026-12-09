using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.Stubs;

public class StubService(IStubRepository stubs) : IStubService
{
    public async Task<StubCallResultDto> PaymentAsync(
        decimal amount,
        string currency,
        string description,
        int? clientId,
        CancellationToken ct = default)
    {
        if (amount <= 0)
            throw new ArgumentException("Amount должен быть больше 0.");

        currency = string.IsNullOrWhiteSpace(currency)
            ? "USD"
            : currency.Trim().ToUpperInvariant();
        description = (description ?? "").Trim();

        var status = "DemoAccepted";
        var detail = $"Платёж {amount} {currency} не списан (демо). {description}";

        await LogAsync(
            "payments",
            $"amount={amount} {currency}; clientId={clientId}",
            status,
            detail,
            ct);

        return StubCallResultDto.Ok(
            "payments",
            status,
            detail,
            new
            {
                amount,
                currency,
                clientId,
                description,
                transactionId = $"DEMO-{Guid.NewGuid():N}"[..16]
            });
    }

    public async Task<StubCallResultDto> NotifyAsync(
        string email,
        string subject,
        string body,
        string? related,
        CancellationToken ct = default)
    {
        email = (email ?? "").Trim();
        subject = (subject ?? "").Trim();
        body = (body ?? "").Trim();

        if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(subject))
            throw new ArgumentException("Укажите RecipientEmail и Subject.");

        var notification = await stubs.AddNotificationAsync(
            new DemoNotification
            {
                RecipientEmail = email,
                Subject = subject,
                Body = body,
                RelatedEntity = string.IsNullOrWhiteSpace(related) ? null : related.Trim(),
                CreatedAt = DateTime.UtcNow
            },
            ct);

        var status = "DemoQueued";
        var detail =
            $"Уведомление id={notification.Id} сохранено локально, письмо не отправлялось.";

        await LogAsync(
            "notifications",
            $"to={email}; subject={subject}",
            status,
            detail,
            ct);

        return StubCallResultDto.Ok(
            "notifications",
            status,
            detail,
            new
            {
                notificationId = notification.Id,
                email,
                subject
            });
    }

    public async Task<StubCallResultDto> BreedAssociationAsync(
        int? horseId,
        string? regNumber,
        string action,
        CancellationToken ct = default)
    {
        action = string.IsNullOrWhiteSpace(action) ? "sync" : action.Trim();
        var status = "DemoSynced";
        var detail = "Обмен с породной ассоциацией не выполнялся (демо).";

        await LogAsync(
            "breed-association",
            $"horseId={horseId}; reg={regNumber}; action={action}",
            status,
            detail,
            ct);

        return StubCallResultDto.Ok(
            "breed-association",
            status,
            detail,
            new
            {
                horseId,
                registrationNumber = regNumber,
                action,
                associationRef = $"ASSOC-DEMO-{DateTime.UtcNow:yyyyMMddHHmmss}"
            });
    }

    public async Task<StubCallResultDto> SemenDeliveryAsync(
        int? stallionId,
        string address,
        string? phone,
        CancellationToken ct = default)
    {
        address = (address ?? "").Trim();
        if (string.IsNullOrEmpty(address))
            throw new ArgumentException("Укажите DeliveryAddress.");

        var status = "DemoQueued";
        var detail =
            "Заказ доставки семени не создавался во внешней системе (демо).";

        await LogAsync(
            "semen-delivery",
            $"stallionId={stallionId}; address={address}",
            status,
            detail,
            ct);

        return StubCallResultDto.Ok(
            "semen-delivery",
            status,
            detail,
            new
            {
                stallionId,
                address,
                phone,
                trackingCode = $"SEED-DEMO-{Guid.NewGuid():N}"[..12]
            });
    }

    public async Task<IReadOnlyList<StubLogItemDto>> ListLogAsync(
        CancellationToken ct = default)
    {
        var list = await stubs.ListLogAsync(50, ct);
        return list.Select(StubLogItemDto.From).ToList();
    }

    public async Task<IReadOnlyList<DemoNotificationDto>> ListNotificationsAsync(
        CancellationToken ct = default)
    {
        var list = await stubs.ListNotificationsAsync(50, ct);
        return list.Select(DemoNotificationDto.From).ToList();
    }

    public string GetCertificateSamplePath()
    {
        // Web копирует Content/stubs/certificate-sample.txt в output directory
        return Path.Combine(
            AppContext.BaseDirectory,
            "Content",
            "stubs",
            "certificate-sample.txt");
    }

    private async Task LogAsync(
        string key,
        string request,
        string status,
        string detail,
        CancellationToken ct)
    {
        await stubs.AddLogAsync(
            new ServiceStubLogEntry
            {
                ServiceKey = key,
                CreatedAt = DateTime.UtcNow,
                RequestSummary = request.Length > 500 ? request[..500] : request,
                ResultStatus = status,
                ResultDetail = detail.Length > 1000 ? detail[..1000] : detail
            },
            ct);
    }
}