namespace Web.Contracts;

public class StubPaymentRequest
{
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "USD";
    public string Description { get; set; } = "";
    public int? ClientId { get; set; }
}