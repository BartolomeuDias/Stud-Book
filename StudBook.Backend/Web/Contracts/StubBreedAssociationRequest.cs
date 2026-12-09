namespace Web.Contracts;

public class StubBreedAssociationRequest
{
    public int? HorseId { get; set; }
    public string? RegistrationNumber { get; set; }
    public string Action { get; set; } = "sync";
}