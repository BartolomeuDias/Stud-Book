using Application.Services.Horses;
using Application.Services.Placements;
using Application.Services.Records;
using Application.Services.Reports;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudBook.Domain;
using Web.Contracts;

namespace Web.Controllers
{
    [ApiController]
    [Route("api/horses")]
    public class HorsesController(
        IHorseService horses,
        IPlacementService placements,
        IHorseRecordService records,
        IStallionHistoryService stallionHistory) : ControllerBase
    {
        /// <summary>
        /// Реестр лошадей трёх категорий (OW-01).
        /// Без параметра — все активные (OwnStallion, ManagedStallion, ClientHorse).
        /// category=OwnStallion|ManagedStallion|ClientHorse — фильтр.
        /// В каждой строке — текущее место (currentLocationName, currentLocationType)
        /// или isOnRanch = false, если открытого размещения нет.
        /// </summary>
        [HttpGet]
        public async Task<IActionResult> List(
            [FromQuery] string? category = null,
            CancellationToken cancellationToken = default)
        {
            HorseCategory? cat = null;
            if (!string.IsNullOrWhiteSpace(category))
            {
                if (!Enum.TryParse<HorseCategory>(category, ignoreCase: true, out var parsed)
                    || parsed == HorseCategory.Ancestor)
                {
                    return BadRequest(new
                    {
                        error = "Invalid category. Use OwnStallion, ManagedStallion or ClientHorse."
                    });
                }
                cat = parsed;
            }

            var items = await horses.ListRegistryAsync(cat, cancellationToken);
            return Ok(items);
        }

        /// <summary>
        /// Карточка лошади с родословной на 2 поколения (OW-02.2, OW-02.3).
        /// </summary>
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetCard(int id, CancellationToken cancellationToken = default)
        {
            var card = await horses.GetCardAsync(id, cancellationToken);
            return card is null ? NotFound() : Ok(card);
        }

        /// <summary>Добавить лошадь в реестр (OW-03).</summary>
        [HttpPost]
        public async Task<IActionResult> Create(
            [FromBody] CreateHorseRequest request,
            CancellationToken cancellationToken = default)
        {
            if (!Enum.TryParse<HorseCategory>(request.Category, ignoreCase: true, out var category)
                || category == HorseCategory.Ancestor)
            {
                return BadRequest(new { error = "Category: OwnStallion, ManagedStallion или ClientHorse." });
            }

            if (!Enum.TryParse<HorseSex>(request.Sex, ignoreCase: true, out var sex))
            {
                return BadRequest(new { error = "Sex: Stallion, Mare или Gelding." });
            }

            DateOnly? dob = null;
            if (!string.IsNullOrWhiteSpace(request.DateOfBirth))
            {
                if (!DateOnly.TryParse(request.DateOfBirth, out var parsedDob))
                    return BadRequest(new { error = "DateOfBirth: ожидается yyyy-MM-dd." });
                dob = parsedDob;
            }

            try
            {
                var card = await horses.CreateAsync(
                    request.Name,
                    category,
                    sex,
                    request.Breed,
                    request.Color,
                    dob,
                    request.RegistrationNumber,
                    request.OwnerClientId,
                    request.SireId,
                    request.DamId,
                    request.Notes,
                    cancellationToken);

                return CreatedAtAction(nameof(GetCard), new { id = card.Id }, card);
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { error = ex.Message });
            }
            catch (DbUpdateException)
            {
                // уникальный RegistrationNumber и т.п.
                return BadRequest(new { error = "Не удалось сохранить: возможно, такой рег. номер уже есть." });
            }
        }

        /// <summary>Обновить лошадь (редактирование в реестре).</summary>
        [HttpPut("{id:int}")]
        public async Task<IActionResult> Update(
            int id,
            [FromBody] UpdateHorseRequest request,
            CancellationToken cancellationToken = default)
        {
            if (!Enum.TryParse<HorseCategory>(request.Category, ignoreCase: true, out var category)
                || category == HorseCategory.Ancestor)
            {
                return BadRequest(new { error = "Category: OwnStallion, ManagedStallion или ClientHorse." });
            }

            if (!Enum.TryParse<HorseSex>(request.Sex, ignoreCase: true, out var sex))
            {
                return BadRequest(new { error = "Sex: Stallion, Mare или Gelding." });
            }

            DateOnly? dob = null;
            if (!string.IsNullOrWhiteSpace(request.DateOfBirth))
            {
                if (!DateOnly.TryParse(request.DateOfBirth, out var parsedDob))
                    return BadRequest(new { error = "DateOfBirth: ожидается yyyy-MM-dd." });
                dob = parsedDob;
            }

            try
            {
                var card = await horses.UpdateAsync(
                    id,
                    request.Name,
                    category,
                    sex,
                    request.Breed,
                    request.Color,
                    dob,
                    request.RegistrationNumber,
                    request.OwnerClientId,
                    request.SireId,
                    request.DamId,
                    request.Notes,
                    cancellationToken);

                return card is null ? NotFound() : Ok(card);
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { error = ex.Message });
            }
            catch (DbUpdateException)
            {
                return BadRequest(new { error = "Не удалось сохранить: возможно, такой рег. номер уже есть." });
            }
        }

        /// <summary>
        /// Убрать лошадь из реестра (мягкое удаление: IsActive = false).
        /// Запись остаётся в БД для родословных.
        /// </summary>
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> Deactivate(int id, CancellationToken cancellationToken = default)
        {
            var ok = await horses.DeactivateAsync(id, cancellationToken);
            return ok ? NoContent() : NotFound();
        }

        /// <summary>Загрузить / заменить фото лошади (JPEG, PNG, WebP, GIF, до 5 МБ).</summary>
        [HttpPost("{id:int}/image")]
        [RequestSizeLimit(6 * 1024 * 1024)]
        public async Task<IActionResult> UploadImage(
            int id,
            IFormFile file,
            CancellationToken cancellationToken = default)
        {
            if (file is null || file.Length == 0)
                return BadRequest(new { error = "Файл не передан." });

            try
            {
                await using var stream = file.OpenReadStream();
                await horses.SetImageAsync(id, stream, file.ContentType, cancellationToken);
                return Ok(new { imageUrl = $"/api/horses/{id}/image" });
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

        /// <summary>Получить фото лошади.</summary>
        [HttpGet("{id:int}/image")]
        public async Task<IActionResult> GetImage(int id, CancellationToken cancellationToken = default)
        {
            var result = await horses.GetImageAsync(id, cancellationToken);
            if (result is null)
                return NotFound();

            var (stream, contentType) = result.Value;
            return File(stream, contentType);
        }

        /// <summary>Удалить фото лошади.</summary>
        [HttpDelete("{id:int}/image")]
        public async Task<IActionResult> DeleteImage(int id, CancellationToken cancellationToken = default)
        {
            var ok = await horses.DeleteImageAsync(id, cancellationToken);
            return ok ? NoContent() : NotFound();
        }

        [HttpGet("{id:int}/placements")]
        public async Task<IActionResult> ListPlacements(
            int id,
            CancellationToken cancellationToken = default)
        {
            try
            {
                var items = await placements.ListByHorseAsync(id, cancellationToken);
                return Ok(items);
            }
            catch (KeyNotFoundException)
            {
                return NotFound();
            }
        }

        /// <summary>Текущее размещение или 404, если не на ранчо (OW-06).</summary>
        [HttpGet("{id:int}/placements/current")]
        public async Task<IActionResult> GetCurrentPlacement(
            int id,
            CancellationToken cancellationToken = default)
        {
            try
            {
                var current = await placements.GetCurrentAsync(id, cancellationToken);
                return current is null ? NotFound(new { message = "not_on_ranch" }) : Ok(current);
            }
            catch (KeyNotFoundException)
            {
                return NotFound();
            }
        }

        /// <summary>Зафиксировать прибытие (OW-04).</summary>
        [HttpPost("{id:int}/placements/arrival")]
        public async Task<IActionResult> RegisterArrival(
            int id,
            [FromBody] ArrivalRequest request,
            CancellationToken cancellationToken = default)
        {
            if (!DateOnly.TryParse(request.ArrivedOn, out var arrivedOn))
                return BadRequest(new { error = "ArrivedOn: ожидается yyyy-MM-dd." });

            try
            {
                var dto = await placements.RegisterArrivalAsync(
                    id,
                    request.LocationId,
                    arrivedOn,
                    request.Origin,
                    request.Notes,
                    cancellationToken);

                return Created($"/api/horses/{id}/placements/{dto.Id}", dto);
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

        /// <summary>Зафиксировать отъезд (OW-05).</summary>
        [HttpPost("{id:int}/placements/departure")]
        public async Task<IActionResult> RegisterDeparture(
            int id,
            [FromBody] DepartureRequest request,
            CancellationToken cancellationToken = default)
        {
            if (!DateOnly.TryParse(request.LeftOn, out var leftOn))
                return BadRequest(new { error = "LeftOn: ожидается yyyy-MM-dd." });

            try
            {
                var dto = await placements.RegisterDepartureAsync(
                    id, leftOn, request.Notes, cancellationToken);
                return Ok(dto);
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

        /// <summary>История записей лошади (OW-07…09). type=Readiness|Incident|Condition — опционально.</summary>
        [HttpGet("{id:int}/records")]
        public async Task<IActionResult> ListRecords(
            int id,
            [FromQuery] string? type = null,
            CancellationToken cancellationToken = default)
        {
            HorseRecordType? parsed = null;
            if (!string.IsNullOrWhiteSpace(type))
            {
                if (!Enum.TryParse<HorseRecordType>(type, ignoreCase: true, out var t))
                    return BadRequest(new { error = "type: Readiness, Incident или Condition." });
                parsed = t;
            }

            try
            {
                var items = await records.ListByHorseAsync(id, parsed, cancellationToken);
                return Ok(items);
            }
            catch (KeyNotFoundException)
            {
                return NotFound();
            }
        }

        /// <summary>Создать запись: готовность / травма / состояние.</summary>
        [HttpPost("{id:int}/records")]
        public async Task<IActionResult> CreateRecord(
            int id,
            [FromBody] CreateHorseRecordRequest request,
            CancellationToken cancellationToken = default)
        {
            if (!Enum.TryParse<HorseRecordType>(request.Type, ignoreCase: true, out var recordType))
                return BadRequest(new { error = "Type: Readiness, Incident или Condition." });

            if (!DateOnly.TryParse(request.RecordedOn, out var recordedOn))
                return BadRequest(new { error = "RecordedOn: ожидается yyyy-MM-dd." });

            DateOnly? validUntil = null;
            if (!string.IsNullOrWhiteSpace(request.ValidUntil))
            {
                if (!DateOnly.TryParse(request.ValidUntil, out var vu))
                    return BadRequest(new { error = "ValidUntil: ожидается yyyy-MM-dd." });
                validUntil = vu;
            }

            try
            {
                var dto = await records.CreateAsync(
                    id,
                    recordType,
                    recordedOn,
                    request.Summary,
                    request.Notes,
                    validUntil,
                    cancellationToken);

                return Created($"/api/horses/{id}/records/{dto.Id}", dto);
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
        /// Справка «История жеребца» за сезон (OW-10).
        /// season — календарный год; если не передан, берётся текущий год.
        /// Случки, происшествия и записи о состоянии фильтруются этим годом.
        /// </summary>
        [HttpGet("{id:int}/stallion-history")]
        public async Task<IActionResult> StallionHistory(
            int id,
            [FromQuery] int? season = null,
            CancellationToken cancellationToken = default)
        {
            var year = season ?? DateTime.UtcNow.Year;
            if (year is < 1900 or > 2200)
                return BadRequest(new { error = "season: ожидается год, например 2026." });

            try
            {
                var dto = await stallionHistory.GetAsync(id, year, cancellationToken);
                return dto is null ? NotFound() : Ok(dto);
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { error = ex.Message });
            }
        }

        /// <summary>Зафиксировать случку (OW-10). Сезон справки — год ServedOn.</summary>
        [HttpPost("{id:int}/matings")]
        public async Task<IActionResult> RegisterMating(
            int id,
            [FromBody] CreateMatingRequest request,
            CancellationToken cancellationToken = default)
        {
            if (!DateOnly.TryParse(request.ServedOn, out var servedOn))
                return BadRequest(new { error = "ServedOn: ожидается yyyy-MM-dd." });

            try
            {
                var dto = await stallionHistory.RegisterMatingAsync(
                    id,
                    request.MareId,
                    servedOn,
                    request.Notes,
                    cancellationToken);

                return Created($"/api/horses/{id}/stallion-history?season={servedOn.Year}", dto);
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
}