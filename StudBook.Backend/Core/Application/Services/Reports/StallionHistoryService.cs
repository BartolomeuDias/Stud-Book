using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.Reports;

public class StallionHistoryService(
    IHorseRepository horses,
    IMatingRepository matings,
    IHorseRecordRepository records) : IStallionHistoryService
{
    public async Task<StallionHistoryDto?> GetAsync(
        int stallionId,
        int season,
        CancellationToken cancellationToken = default)
    {
        var stallion = await horses.GetByIdAsync(stallionId, cancellationToken);
        if (stallion is null)
            return null;

        EnsureBreedingStallion(stallion);

        var seasonMatings = await matings.ListByStallionSeasonAsync(stallionId, season, cancellationToken);
        var history = await records.ListByHorseAsync(stallionId, cancellationToken: cancellationToken);
        var inSeason = history
            .Where(r => r.RecordedOn.Year == season)
            .OrderBy(r => r.RecordedOn)
            .ThenBy(r => r.Id)
            .ToList();

        return new StallionHistoryDto(
            stallion.Id,
            stallion.Name,
            stallion.Category.ToString(),
            season,
            seasonMatings.Count,
            seasonMatings.Select(m => MatingDto.From(m)).ToList(),
            inSeason.Where(r => r.Type == HorseRecordType.Incident).Select(HorseRecordDto.From).ToList(),
            inSeason.Where(r => r.Type == HorseRecordType.Condition).Select(HorseRecordDto.From).ToList());
    }

    public async Task<MatingDto> RegisterMatingAsync(
        int stallionId,
        int mareId,
        DateOnly servedOn,
        string notes,
        CancellationToken cancellationToken = default)
    {
        var stallion = await horses.GetByIdAsync(stallionId, cancellationToken)
            ?? throw new KeyNotFoundException($"Лошадь id={stallionId} не найдена.");

        EnsureBreedingStallion(stallion);

        if (mareId == stallionId)
            throw new ArgumentException("Жеребец и кобыла не могут быть одной записью.");

        var mare = await horses.GetByIdAsync(mareId, cancellationToken)
            ?? throw new ArgumentException($"Кобыла id={mareId} не найдена.");

        if (mare.Sex != HorseSex.Mare)
            throw new ArgumentException("Вторая лошадь должна быть кобылой (Mare).");

        notes = (notes ?? "").Trim();

        var mating = new Mating
        {
            StallionId = stallionId,
            MareId = mareId,
            ServedOn = servedOn,
            Notes = notes
        };

        var created = await matings.AddAsync(mating, cancellationToken);
        return MatingDto.From(created, mare.Name);
    }

    private static void EnsureBreedingStallion(Horse stallion)
    {
        if (stallion.Sex != HorseSex.Stallion
            || stallion.Category is not (HorseCategory.OwnStallion or HorseCategory.ManagedStallion))
        {
            throw new ArgumentException(
                "Справка и запись случки доступны только для жеребца ранчо (OwnStallion или ManagedStallion).");
        }
    }
}
