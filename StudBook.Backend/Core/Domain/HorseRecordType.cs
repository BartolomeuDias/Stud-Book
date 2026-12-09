namespace StudBook.Domain;

public enum HorseRecordType
{
    /// <summary>Готовность кобылы к случке (OW-07).</summary>
    Readiness,

    /// <summary>Травма или происшествие (OW-08).</summary>
    Incident,

    /// <summary>Общее состояние (OW-09).</summary>
    Condition
}