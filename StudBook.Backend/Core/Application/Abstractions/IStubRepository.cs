using StudBook.Domain;

namespace Application.Abstractions;

public interface IStubRepository
{
    Task AddLogAsync(ServiceStubLogEntry entry, CancellationToken ct = default);
    Task<IReadOnlyList<ServiceStubLogEntry>> ListLogAsync(int take = 50, CancellationToken ct = default);

    Task<DemoNotification> AddNotificationAsync(DemoNotification n, CancellationToken ct = default);
    Task<IReadOnlyList<DemoNotification>> ListNotificationsAsync(int take = 50, CancellationToken ct = default);
}