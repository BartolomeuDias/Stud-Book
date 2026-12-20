using Application.Services.BreedingRequests;
using Microsoft.AspNetCore.Mvc;
using StudBook.Domain;
using Web.Contracts;

namespace Web.Controllers;

[ApiController]
[Route("api/breeding-requests")]
public class BreedingRequestsController(IBreedingRequestService requests) : ControllerBase
{
    /// <summary>
    /// Входящие заявки клиентов и их статусы (OW-16).
    /// clientId — история и статусы заявок этого клиента (CL-05, CL-06).
    /// Без параметров — все заявки, новые сверху.
    /// status=Pending|Accepted|Rejected — фильтр.
    /// </summary>
    [HttpGet]
    public async Task<IActionResult> List(
        [FromQuery] string? status = null,
        [FromQuery] int? clientId = null,
        CancellationToken cancellationToken = default)
    {
        BreedingRequestStatus? parsed = null;
        if (!string.IsNullOrWhiteSpace(status))
        {
            if (!Enum.TryParse<BreedingRequestStatus>(status, ignoreCase: true, out var value))
            {
                return BadRequest(new
                {
                    error = "status: Pending, Accepted или Rejected."
                });
            }
            parsed = value;
        }

        try
        {
            var items = await requests.ListAsync(parsed, clientId, cancellationToken);
            return Ok(items);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
    }

    /// <summary>
    /// Статус одной заявки (CL-05).
    /// clientId ограничивает ответ заявками этого клиента.
    /// </summary>
    [HttpGet("{id:int}")]
    public async Task<IActionResult> Get(
        int id,
        [FromQuery] int? clientId = null,
        CancellationToken cancellationToken = default)
    {
        var item = await requests.GetAsync(id, clientId, cancellationToken);
        return item is null ? NotFound() : Ok(item);
    }

    /// <summary>
    /// Подать заявку на случку (CL-01, CL-02).
    /// Клиент указывает свою кобылу, жеребца ранчо и желаемый период.
    /// Заявка сохраняется со статусом Pending. Проверку пары делает сотрудник отдельно.
    /// </summary>
    [HttpPost]
    public async Task<IActionResult> Create(
        [FromBody] CreateBreedingRequest request,
        CancellationToken cancellationToken = default)
    {
        if (!DateOnly.TryParse(request.PeriodStart, out var periodStart))
            return BadRequest(new { error = "PeriodStart: ожидается yyyy-MM-dd." });
        if (!DateOnly.TryParse(request.PeriodEnd, out var periodEnd))
            return BadRequest(new { error = "PeriodEnd: ожидается yyyy-MM-dd." });

        try
        {
            var created = await requests.CreateAsync(
                request.ClientId,
                request.MareId,
                request.StallionId,
                periodStart,
                periodEnd,
                cancellationToken);

            return Created($"/api/breeding-requests/{created.Id}", created);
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

    /// <summary>
    /// Принять заявку после проверки пары (OW-17).
    /// Проверка идёт на дату PeriodStart. Если пара запрещена, заявка остаётся Pending.
    /// </summary>
    [HttpPost("{id:int}/accept")]
    public async Task<IActionResult> Accept(int id, CancellationToken cancellationToken = default)
    {
        try
        {
            var item = await requests.AcceptAsync(id, cancellationToken);
            return Ok(item);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (PairDeniedException ex)
        {
            return BadRequest(new { error = ex.Message, ruleCode = ex.RuleCode });
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }

    /// <summary>
    /// Отклонить заявку после проверки пары (OW-17).
    /// Если reason пустой, сохраняется причина запрета из проверки.
    /// Если пара допустима, reason обязателен.
    /// </summary>
    [HttpPost("{id:int}/reject")]
    public async Task<IActionResult> Reject(
        int id,
        [FromBody] RejectBreedingRequest? body,
        CancellationToken cancellationToken = default)
    {
        try
        {
            var item = await requests.RejectAsync(id, body?.Reason, cancellationToken);
            return Ok(item);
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
}
