namespace StudBook.Domain;

public class DemoNotification
{
    public int Id { get; set; }
    public string RecipientEmail { get; set; } = "";
    public string Subject { get; set; } = "";
    public string Body { get; set; } = "";
    public string? RelatedEntity { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}