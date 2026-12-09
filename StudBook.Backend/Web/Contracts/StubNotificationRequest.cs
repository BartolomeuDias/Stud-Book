namespace Web.Contracts;

public class StubNotificationRequest
{
    public string RecipientEmail { get; set; } = "";
    public string Subject { get; set; } = "";
    public string Body { get; set; } = "";
    public string? RelatedEntity { get; set; }
}