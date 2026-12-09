using StudBook.Domain;

namespace Application.DTOs;

public record DemoNotificationDto(
    int Id,
    string RecipientEmail,
    string Subject,
    string Body,
    string? RelatedEntity,
    string CreatedAt)
{
    public static DemoNotificationDto From(DemoNotification n) => new(
        n.Id,
        n.RecipientEmail,
        n.Subject,
        n.Body,
        n.RelatedEntity,
        n.CreatedAt.ToString("O"));
}