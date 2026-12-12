namespace Application.DTOs;

/// <summary>
/// Справка «Перемещения и контакты» за период (OW-11).
/// Контакт (устав, А-7): случка либо совместное пребывание в одном месте.
/// </summary>
public record MovementContactReportDto(
    string From,
    string To,
    IReadOnlyList<RanchPresenceDto> Horses,
    IReadOnlyList<HorseContactDto> Contacts);

/// <summary>Один заезд на ранчо, пересекающий период. Переезды между денниками внутрь заезда не дробят строку.</summary>
public record RanchPresenceDto(
    int HorseId,
    string HorseName,
    string Category,
    string? Origin,
    string ArrivedOn,
    string? LeftOn);

/// <summary>Kind: SharedLocation или Mating.</summary>
public record HorseContactDto(
    string Kind,
    int HorseId,
    string HorseName,
    int OtherHorseId,
    string OtherHorseName,
    string? LocationName,
    string From,
    string To);
