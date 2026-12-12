using Application.Services.Reports;
using Microsoft.AspNetCore.Mvc;

namespace Web.Controllers;

[ApiController]
[Route("api/reports")]
public class ReportsController(IMovementReportService movements) : ControllerBase
{
    /// <summary>
    /// Справка «Перемещения и контакты» за период (OW-11).
    /// from и to — yyyy-MM-dd, границы включительно.
    /// Лошади — заезды, пересекающие период, и откуда лошадь прибыла на ранчо.
    /// У заезда: isStillOnRanch (нет даты отъезда) и contactCount за период.
    /// Контакты: SharedLocation (одно место в пересекающиеся даты) и Mating (случка в периоде).
    /// </summary>
    [HttpGet("movements")]
    public async Task<IActionResult> Movements(
        [FromQuery] string? from,
        [FromQuery] string? to,
        CancellationToken cancellationToken = default)
    {
        if (!DateOnly.TryParse(from, out var periodFrom) || !DateOnly.TryParse(to, out var periodTo))
            return BadRequest(new { error = "from и to: ожидается yyyy-MM-dd." });

        try
        {
            var report = await movements.GetAsync(periodFrom, periodTo, cancellationToken);
            return Ok(report);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }
}
