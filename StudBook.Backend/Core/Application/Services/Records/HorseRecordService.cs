using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.Records;

public class HorseRecordService(
    IHorseRecordRepository records,
    IHorseRepository horses) : IHorseRecordService
{
    public async Task<IReadOnlyList<HorseRecordDto>> ListByHorseAsync(
        int horseId,
        HorseRecordType? type = null,
        CancellationToken cancellationToken = default)
    {
        await EnsureHorseExistsAsync(horseId, cancellationToken);
        var list = await records.ListByHorseAsync(horseId, type, cancellationToken);
        return list.Select(HorseRecordDto.From).ToList();
    }

    public async Task<HorseRecordDto> CreateAsync(
        int horseId,
        HorseRecordType type,
        DateOnly recordedOn,
        string summary,
        string notes,
        DateOnly? validUntil,
        CancellationToken cancellationToken = default)
    {
        var horse = await horses.GetByIdAsync(horseId, cancellationToken)
            ?? throw new KeyNotFoundException($"Лошадь id={horseId} не найдена.");

        summary = (summary ?? "").Trim();
        notes = (notes ?? "").Trim();

        if (string.IsNullOrEmpty(summary))
            throw new ArgumentException("Укажите краткий итог (Summary).");

        if (type == HorseRecordType.Readiness)
        {
            if (horse.Sex != HorseSex.Mare)
                throw new ArgumentException(
                    "Запись о готовности допускается только для кобыл (Mare).");

            // ValidUntil необязателен; если задан — не раньше даты записи
            if (validUntil.HasValue && validUntil.Value < recordedOn)
                throw new ArgumentException(
                    "ValidUntil не может быть раньше даты записи.");
        }
        else
        {
            // для Incident/Condition срок действия не используется
            validUntil = null;
        }

        var entity = new HorseRecord
        {
            HorseId = horseId,
            Type = type,
            RecordedOn = recordedOn,
            Summary = summary,
            Notes = notes,
            ValidUntil = validUntil,
            CreatedAt = DateTime.UtcNow
        };

        var created = await records.AddAsync(entity, cancellationToken);
        return HorseRecordDto.From(created);
    }

    private async Task EnsureHorseExistsAsync(int horseId, CancellationToken ct)
    {
        var horse = await horses.GetByIdAsync(horseId, ct);
        if (horse is null)
            throw new KeyNotFoundException($"Лошадь id={horseId} не найдена.");
    }
}