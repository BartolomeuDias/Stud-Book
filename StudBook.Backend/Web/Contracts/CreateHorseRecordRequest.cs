namespace Web.Contracts;

/// <summary>
/// Единый запрос журнала. Type: Readiness | Incident | Condition.
/// </summary>
public class CreateHorseRecordRequest
{
    /// <summary>Readiness | Incident | Condition</summary>
    public string Type { get; set; } = "";

    /// <summary>yyyy-MM-dd</summary>
    public string RecordedOn { get; set; } = "";

    /// <summary>
    /// Readiness: Ready / NotReady (или свободный краткий итог).
    /// Incident / Condition: краткий заголовок.
    /// </summary>
    public string Summary { get; set; } = "";

    public string Notes { get; set; } = "";

    /// <summary>Только для Readiness, yyyy-MM-dd.</summary>
    public string? ValidUntil { get; set; }
}