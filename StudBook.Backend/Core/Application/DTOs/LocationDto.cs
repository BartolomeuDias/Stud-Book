using StudBook.Domain;

namespace Application.DTOs;

public record LocationDto(int Id, string Name, string Type)
{
    public static LocationDto From(Location l) =>
        new(l.Id, l.Name, l.Type.ToString());
}