namespace Application.DTOs;

/// <summary>
/// Результат проверки пары (OW-13, OW-14).
/// При запрете reason — текст правила, которое сработало первым по приоритету.
/// kinshipDetail заполняется, если этот запрет — близкое родство.
/// </summary>
public record PairCheckDto(
    int StallionId,
    string StallionName,
    int MareId,
    string MareName,
    string PlannedOn,
    bool Allowed,
    string? RuleCode,
    string? Reason,
    string? KinshipDetail);
