using Application.Abstractions;
using Microsoft.EntityFrameworkCore;
using StudBook.Domain;

namespace Infrastructure.Persistence;

public class StubRepository(StudBookDbContext db) : IStubRepository
{
    public async Task AddLogAsync(ServiceStubLogEntry entry, CancellationToken ct = default)
    {
        db.ServiceStubLogs.Add(entry);
        await db.SaveChangesAsync(ct);
    }

    public async Task<IReadOnlyList<ServiceStubLogEntry>> ListLogAsync(
        int take = 50, CancellationToken ct = default) =>
        await db.ServiceStubLogs.AsNoTracking()
            .OrderByDescending(x => x.CreatedAt)
            .Take(take)
            .ToListAsync(ct);

    public async Task<DemoNotification> AddNotificationAsync(
        DemoNotification n, CancellationToken ct = default)
    {
        db.DemoNotifications.Add(n);
        await db.SaveChangesAsync(ct);
        return n;
    }

    public async Task<IReadOnlyList<DemoNotification>> ListNotificationsAsync(
        int take = 50, CancellationToken ct = default) =>
        await db.DemoNotifications.AsNoTracking()
            .OrderByDescending(x => x.CreatedAt)
            .Take(take)
            .ToListAsync(ct);
}