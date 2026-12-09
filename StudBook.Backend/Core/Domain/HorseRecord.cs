namespace StudBook.Domain;

/// <summary>
/// Запись в истории лошади: готовность, травма/происшествие или состояние.
/// </summary>
public class HorseRecord
{
    public int Id { get; set; }

    public int HorseId { get; set; }
    public Horse? Horse { get; set; }

    public HorseRecordType Type { get; set; }

    public DateOnly RecordedOn { get; set; }

    /// <summary>
    /// Краткий итог: Ready / NotReady, тип травмы, оценка состояния и т.п.
    /// </summary>
    public string Summary { get; set; } = "";

    /// <summary>Подробности (ветеринар, обстоятельства).</summary>
    public string Notes { get; set; } = "";

    /// <summary>
    /// Для Readiness: до какой даты запись считается актуальной. Иначе null.
    /// </summary>
    public DateOnly? ValidUntil { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}