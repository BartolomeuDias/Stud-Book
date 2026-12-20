namespace StudBook.Domain;

/// <summary>
/// Заявка клиента на случку: кобыла, жеребец и желаемый период (CL-01, CL-02).
/// Заказ семени сюда не входит.
/// </summary>
public class BreedingRequest
{
    public int Id { get; set; }

    public int ClientId { get; set; }
    public Client? Client { get; set; }

    public int MareId { get; set; }
    public Horse? Mare { get; set; }

    public int StallionId { get; set; }
    public Horse? Stallion { get; set; }

    public DateOnly PeriodStart { get; set; }
    public DateOnly PeriodEnd { get; set; }

    public BreedingRequestStatus Status { get; set; } = BreedingRequestStatus.Pending;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
