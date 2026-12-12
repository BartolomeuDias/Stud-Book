namespace Application.DTOs;

/// <summary>
/// Справка «История жеребца» за сезон (OW-10).
/// Сезон — календарный год: случки, происшествия и записи о состоянии за этот год.
/// </summary>
public record StallionHistoryDto(
    int StallionId,
    string StallionName,
    string Category,
    int Season,
    int MatingCount,
    IReadOnlyList<MatingDto> Matings,
    IReadOnlyList<HorseRecordDto> Incidents,
    IReadOnlyList<HorseRecordDto> Conditions);
