using StudBook.Domain;
using Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Infrastructure.Seed;

namespace StudBook.Infrastructure.Seed;

public class DatabaseSeeder(StudBookDbContext db)
{
    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        await db.Database.MigrateAsync(cancellationToken);
 
        var data = DemoDataReader.Read();

        if (!await db.Horses.AnyAsync(cancellationToken))
        {
            // Записи в JSON идут «родители раньше детей», id заданы явно.
            db.Users.AddRange(data.Users);
            db.Clients.AddRange(data.Clients);
            db.Locations.AddRange(data.Locations);
            db.Horses.AddRange(data.Horses);
            db.HorsePlacements.AddRange(data.Placements);
            db.CompatibilityRules.AddRange(data.CompatibilityRules);
            db.HorseRecords.AddRange(data.Records);
            db.Matings.AddRange(data.Matings);
            await db.SaveChangesAsync(cancellationToken);
        }
        else
        {
            await AddStallionHistoryDemoIfMissingAsync(data, cancellationToken);
        }

        await ResetSequencesAsync(cancellationToken);
    }

    /// <summary>
    /// Уже заполненная база (том Docker) не пересоздаётся. Случки и журнал жеребцов
    /// дописываются, только если это демоданные Iron Duke и таких строк ещё нет.
    /// </summary>
    private async Task AddStallionHistoryDemoIfMissingAsync(DemoData data, CancellationToken cancellationToken)
    {
        var hasIronDuke = await db.Horses.AnyAsync(
            h => h.Id == 28 && h.Name == "Iron Duke",
            cancellationToken);
        if (!hasIronDuke)
            return;

        if (!await db.Matings.AnyAsync(cancellationToken))
            db.Matings.AddRange(data.Matings);

        var recordsAlreadyStored = await db.HorseRecords.AnyAsync(cancellationToken);
        foreach (var record in data.Records)
        {
            var exists = await db.HorseRecords.AnyAsync(
                r => r.HorseId == record.HorseId
                    && r.Type == record.Type
                    && r.RecordedOn == record.RecordedOn
                    && r.Summary == record.Summary,
                cancellationToken);
            if (exists)
                continue;

            if (recordsAlreadyStored)
                record.Id = 0;

            db.HorseRecords.Add(record);
        }

        await db.SaveChangesAsync(cancellationToken);
    }
 
    /// <summary>
    /// Демоданные вставлены с явными Id, поэтому счётчики Id в PostgreSQL надо подвинуть,
    /// иначе первая же новая запись (например, OW-03) упадёт на дубликате ключа.
    /// </summary>
    private async Task ResetSequencesAsync(CancellationToken cancellationToken)
    {
        var entityTypes = new[]
        {
            typeof(User), typeof(Client), typeof(Location),
            typeof(Horse), typeof(HorsePlacement), typeof(CompatibilityRule),
            typeof(HorseRecord), typeof(Mating), typeof(BreedingRequest)
        };

        foreach (var type in entityTypes)
        {
            var table = db.Model.FindEntityType(type)!.GetTableName()!; // имя из модели EF, не пользовательский ввод
#pragma warning disable EF1002
            await db.Database.ExecuteSqlRawAsync(
                $"""
                SELECT setval(
                    pg_get_serial_sequence('"{table}"', 'Id'),
                    GREATEST(COALESCE((SELECT MAX("Id") FROM "{table}"), 1), 1),
                    EXISTS (SELECT 1 FROM "{table}"))
                """,
                cancellationToken);
#pragma warning restore EF1002
        }
    }
}