using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.Records;

public interface IHorseRecordService
{
    Task<IReadOnlyList<HorseRecordDto>> ListByHorseAsync(
        int horseId,
        HorseRecordType? type = null,
        CancellationToken cancellationToken = default);

    Task<HorseRecordDto> CreateAsync(
        int horseId,
        HorseRecordType type,
        DateOnly recordedOn,
        string summary,
        string notes,
        DateOnly? validUntil,
        CancellationToken cancellationToken = default);
}