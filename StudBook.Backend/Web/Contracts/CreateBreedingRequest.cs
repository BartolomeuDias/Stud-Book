namespace Web.Contracts;

/// <summary>Подать заявку на случку (CL-01, CL-02). Даты — yyyy-MM-dd.</summary>
public class CreateBreedingRequest
{
    public int ClientId { get; set; }
    public int MareId { get; set; }
    public int StallionId { get; set; }
    public string PeriodStart { get; set; } = "";
    public string PeriodEnd { get; set; } = "";
}
