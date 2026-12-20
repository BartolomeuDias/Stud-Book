using Application.Services.CompatibilityRules;
using Microsoft.AspNetCore.Mvc;
using Web.Contracts;

namespace Web.Controllers;

[ApiController]
[Route("api/compatibility-rules")]
public class CompatibilityRulesController(
    ICompatibilityRuleService rules,
    IPairCheckService pairCheck) : ControllerBase
{
    /// <summary>
    /// Проверить пару на дату (OW-13, OW-14).
    /// Активные правила идут по приоритету. Первое сработавшее даёт ruleCode и reason.
    /// violations перечисляет все сработавшие правила.
    /// Если среди запретов есть родство, kinshipDetail называет конкретную связь.
    /// </summary>
    [HttpGet("check")]
    public async Task<IActionResult> Check(
        [FromQuery] int stallionId,
        [FromQuery] int mareId,
        [FromQuery] string? plannedOn,
        CancellationToken cancellationToken = default)
    {
        if (!DateOnly.TryParse(plannedOn, out var date))
            return BadRequest(new { error = "plannedOn: ожидается yyyy-MM-dd." });

        try
        {
            var result = await pairCheck.CheckAsync(stallionId, mareId, date, cancellationToken);
            return Ok(result);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }

    /// <summary>Единая таблица правил допустимости пар (OW-15).</summary>
    [HttpGet]
    public async Task<IActionResult> List(CancellationToken cancellationToken = default)
    {
        var items = await rules.ListAsync(cancellationToken);
        return Ok(items);
    }

    /// <summary>Обновить активность / приоритет / порог / источник согласования.</summary>
    [HttpPatch("{id:int}")]
    public async Task<IActionResult> Update(
        int id,
        [FromBody] UpdateCompatibilityRuleRequest request,
        CancellationToken cancellationToken = default)
    {
        try
        {
            var item = await rules.UpdateAsync(
                id,
                request.IsActive,
                request.Priority,
                request.Threshold,
                request.ThresholdUnit,
                request.Source,
                cancellationToken);

            return item is null ? NotFound() : Ok(item);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }
}