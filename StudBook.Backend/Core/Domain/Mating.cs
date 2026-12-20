namespace StudBook.Domain;

/// <summary>
/// Случка: жеребец покрыл кобылу в конкретный день.
/// Сезон справки — календарный год даты (OW-10). Заказы семени сюда не входят.
/// </summary>
public class Mating
{
    public int Id { get; set; }

    public int StallionId { get; set; }
    public Horse? Stallion { get; set; }

    public int MareId { get; set; }
    public Horse? Mare { get; set; }

    public DateOnly ServedOn { get; set; }

    public string Notes { get; set; } = "";
}
