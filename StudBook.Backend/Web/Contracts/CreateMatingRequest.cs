namespace Web.Contracts;

/// <summary>Запись случки (OW-10). Сезон справки — год ServedOn.</summary>
public class CreateMatingRequest
{
    public int MareId { get; set; }

    /// <summary>yyyy-MM-dd</summary>
    public string ServedOn { get; set; } = "";

    public string Notes { get; set; } = "";
}
