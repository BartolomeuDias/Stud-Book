using StudBook.Domain;

namespace Application.DTOs;

public record StubLogItemDto(
    int Id,
    string ServiceKey,
    string CreatedAt,
    string RequestSummary,
    string ResultStatus,
    string ResultDetail)
{
    public static StubLogItemDto From(ServiceStubLogEntry e) => new(
        e.Id,
        e.ServiceKey,
        e.CreatedAt.ToString("O"),
        e.RequestSummary,
        e.ResultStatus,
        e.ResultDetail);
}