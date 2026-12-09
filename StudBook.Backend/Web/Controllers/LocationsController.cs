using Application.Services.Placements;
using Microsoft.AspNetCore.Mvc;

namespace Web.Controllers;

[ApiController]
[Route("api/locations")]
public class LocationsController(IPlacementService placements) : ControllerBase
{
    /// <summary>Справочник мест содержания (денники, загоны).</summary>
    [HttpGet]
    public async Task<IActionResult> List(CancellationToken cancellationToken = default)
    {
        var items = await placements.ListLocationsAsync(cancellationToken);
        return Ok(items);
    }
}