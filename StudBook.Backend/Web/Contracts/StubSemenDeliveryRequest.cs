namespace Web.Contracts;

public class StubSemenDeliveryRequest
{
    public int? StallionId { get; set; }
    public string DeliveryAddress { get; set; } = "";
    public string? ContactPhone { get; set; }
}