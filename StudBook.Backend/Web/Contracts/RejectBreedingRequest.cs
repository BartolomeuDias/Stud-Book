namespace Web.Contracts;

/// <summary>
/// Отклонить заявку (OW-17).
/// reason можно не передавать, если проверка пары уже дала причину запрета.
/// </summary>
public class RejectBreedingRequest
{
    public string? Reason { get; set; }
}
