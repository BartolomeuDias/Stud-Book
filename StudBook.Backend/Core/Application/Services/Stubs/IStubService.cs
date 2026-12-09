using Application.DTOs;

namespace Application.Services.Stubs;

public interface IStubService
{
    Task<StubCallResultDto> PaymentAsync(decimal amount, string currency, string description, int? clientId, CancellationToken ct = default);
    Task<StubCallResultDto> NotifyAsync(string email, string subject, string body, string? related, CancellationToken ct = default);
    Task<StubCallResultDto> BreedAssociationAsync(int? horseId, string? regNumber, string action, CancellationToken ct = default);
    Task<StubCallResultDto> SemenDeliveryAsync(int? stallionId, string address, string? phone, CancellationToken ct = default);

    Task<IReadOnlyList<StubLogItemDto>> ListLogAsync(CancellationToken ct = default);
    Task<IReadOnlyList<DemoNotificationDto>> ListNotificationsAsync(CancellationToken ct = default);

    /// <summary>Путь к статичному образцу справки (OW-12).</summary>
    string GetCertificateSamplePath();
}