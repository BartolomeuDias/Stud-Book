using Application.Services.BreedingRequests;
using Microsoft.AspNetCore.Mvc;
using Web.Contracts;

namespace Web.Controllers;

[ApiController]
[Route("api/breeding-requests")]
public class BreedingRequestsController(IBreedingRequestService requests) : ControllerBase
{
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
}
