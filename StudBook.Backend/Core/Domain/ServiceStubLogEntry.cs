namespace StudBook.Domain;

public class ServiceStubLogEntry
{
    public int Id { get; set; }
    public string ServiceKey { get; set; } = "";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public string RequestSummary { get; set; } = "";
    public string ResultStatus { get; set; } = "";
    public string ResultDetail { get; set; } = "";
}