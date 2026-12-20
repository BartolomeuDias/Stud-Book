namespace Application.Services.BreedingRequests;

/// <summary>Принять заявку нельзя: проверка пары вернула запрет.</summary>
public class PairDeniedException(string ruleCode, string reason) : Exception(reason)
{
    public string RuleCode { get; } = ruleCode;
}
