namespace Application.DTOs;

public record StubCallResultDto(
    bool DemoMode,
    string Service,
    string Status,
    string Message,
    object? Echo,
    DateTime Timestamp)
{
    public static StubCallResultDto Ok(
        string service,
        string status,
        string message,
        object? echo = null) =>
        new(true, service, status, message, echo, DateTime.UtcNow);
}