using Application.Services.Stubs;
using Microsoft.AspNetCore.Mvc;
using Web.Contracts;

namespace Web.Controllers;

[ApiController]
[Route("api/stubs")]
public class StubsController(IStubService stubs) : ControllerBase
{
    /// <summary>SH-05: заглушка платежей.</summary>
    [HttpPost("payments")]
    public async Task<IActionResult> Payment(
        [FromBody] StubPaymentRequest request,
        CancellationToken cancellationToken = default)
    {
        try
        {
            var result = await stubs.PaymentAsync(
                request.Amount, request.Currency, request.Description, request.ClientId, cancellationToken);
            return Ok(result);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { error = ex.Message, demoMode = true });
        }
    }

    /// <summary>SH-05 + CL-07: заглушка рассылки (сохраняет demo-уведомление).</summary>
    [HttpPost("notifications")]
    public async Task<IActionResult> Notify(
        [FromBody] StubNotificationRequest request,
        CancellationToken cancellationToken = default)
    {
        try
        {
            var result = await stubs.NotifyAsync(
                request.RecipientEmail, request.Subject, request.Body, request.RelatedEntity, cancellationToken);
            return Ok(result);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { error = ex.Message, demoMode = true });
        }
    }

    /// <summary>CL-07: список demo-уведомлений.</summary>
    [HttpGet("notifications")]
    public async Task<IActionResult> ListNotifications(CancellationToken cancellationToken = default)
    {
        var items = await stubs.ListNotificationsAsync(cancellationToken);
        return Ok(new { demoMode = true, items });
    }

    /// <summary>SH-05: заглушка породной ассоциации.</summary>
    [HttpPost("breed-association")]
    public async Task<IActionResult> BreedAssociation(
        [FromBody] StubBreedAssociationRequest request,
        CancellationToken cancellationToken = default)
    {
        var result = await stubs.BreedAssociationAsync(
            request.HorseId, request.RegistrationNumber, request.Action, cancellationToken);
        return Ok(result);
    }

    /// <summary>SH-05: заглушка доставки семени.</summary>
    [HttpPost("semen-delivery")]
    public async Task<IActionResult> SemenDelivery(
        [FromBody] StubSemenDeliveryRequest request,
        CancellationToken cancellationToken = default)
    {
        try
        {
            var result = await stubs.SemenDeliveryAsync(
                request.StallionId, request.DeliveryAddress, request.ContactPhone, cancellationToken);
            return Ok(result);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { error = ex.Message, demoMode = true });
        }
    }

    /// <summary>OW-12: статичный образец справки.</summary>
    [HttpGet("certificates/sample")]
    public async Task<IActionResult> CertificateSample(CancellationToken cancellationToken = default)
    {
        var path = stubs.GetCertificateSamplePath();
        if (!System.IO.File.Exists(path))
            return NotFound(new { error = "Sample file not found", demoMode = true });

        // пишем в лог факт «выгрузки»
        _ = stubs; // лог можно вызвать отдельным методом LogCertificateDownload — упрощённо:
        var bytes = await System.IO.File.ReadAllBytesAsync(path, cancellationToken);
        return File(bytes, "text/plain", "certificate-sample-demo.txt");
    }

    /// <summary>Журнал вызовов заглушек.</summary>
    [HttpGet("log")]
    public async Task<IActionResult> Log(CancellationToken cancellationToken = default)
    {
        var items = await stubs.ListLogAsync(cancellationToken);
        return Ok(new { demoMode = true, items });
    }
}