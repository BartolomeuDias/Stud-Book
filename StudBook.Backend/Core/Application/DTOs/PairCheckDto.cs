namespace Application.DTOs;

/// <summary>Одно сработавшее правило проверки пары.</summary>
public record PairCheckViolationDto(
    string RuleCode,
    string Reason,
    string? KinshipDetail);

/// <summary>
/// Результат проверки пары (OW-13, OW-14).
/// При запрете ruleCode и reason относятся к первому правилу по приоритету.
/// violations — все сработавшие правила в том же порядке.
/// kinshipDetail заполняется, если среди запретов есть близкое родство.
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
    string? KinshipDetail,
    IReadOnlyList<PairCheckViolationDto> Violations);
