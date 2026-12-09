namespace Web.Contracts;

public class ArrivalRequest
{
    public int LocationId { get; set; }
    /// <summary>yyyy-MM-dd</summary>
    public string ArrivedOn { get; set; } = "";
    public string? Origin { get; set; }
    public string Notes { get; set; } = "";
}