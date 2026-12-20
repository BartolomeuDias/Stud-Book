using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.Horses
{
    public class HorseService(IHorseRepository horses, IClientRepository clients, IHorseImageStorage imageStorage) : IHorseService
    {
        public async Task<IReadOnlyList<HorseListItemDto>> ListRegistryAsync(
            HorseCategory? category = null,
            CancellationToken cancellationToken = default)
        {
            var list = await horses.ListActiveAsync(category, cancellationToken);
            return list.Select(h => HorseListItemDto.From(h, OpenPlacement(h))).ToList();
        }

        public async Task<HorseCardDto?> GetCardAsync(
        int id,
        CancellationToken cancellationToken = default)
        {
            var horse = await horses.GetByIdAsync(id, cancellationToken);
            return horse is null ? null : HorseCardDto.From(horse);
        }

        public async Task<HorseCardDto> CreateAsync(
            string name,
            HorseCategory category,
            HorseSex sex,
            string breed,
            string color,
            DateOnly? dateOfBirth,
            string? registrationNumber,
            int? ownerClientId,
            int? sireId,
            int? damId,
            string notes,
            CancellationToken cancellationToken = default)
        {
            name = (name ?? "").Trim();
            breed = (breed ?? "").Trim();
            color = (color ?? "").Trim();
            registrationNumber = string.IsNullOrWhiteSpace(registrationNumber)
                ? null
                : registrationNumber.Trim();
            notes = (notes ?? "").Trim();

            if (string.IsNullOrEmpty(name))
                throw new ArgumentException("Укажите кличку.");
            if (string.IsNullOrEmpty(breed))
                throw new ArgumentException("Укажите породу.");
            if (string.IsNullOrEmpty(color))
                throw new ArgumentException("Укажите масть.");

            if (category == HorseCategory.Ancestor)
                throw new ArgumentException("В реестр нельзя добавить запись категории Ancestor.");

            if (category == HorseCategory.OwnStallion && ownerClientId.HasValue)
                throw new ArgumentException("У собственного жеребца ранчо не должно быть владельца-клиента.");

            if (category is HorseCategory.ManagedStallion or HorseCategory.ClientHorse
                && !ownerClientId.HasValue)
                throw new ArgumentException("Для этой категории укажите владельца-клиента.");

            if (ownerClientId.HasValue)
            {
                var allClients = await clients.ListAsync(cancellationToken);
                if (allClients.All(c => c.Id != ownerClientId.Value))
                    throw new ArgumentException($"Клиент id={ownerClientId} не найден.");
            }

            if (sireId.HasValue)
            {
                var sire = await horses.GetByIdAsync(sireId.Value, cancellationToken)
                    ?? throw new ArgumentException($"Отец id={sireId} не найден.");
                if (sire.Sex != HorseSex.Stallion)
                    throw new ArgumentException("Отец должен быть жеребцом (Stallion).");
            }

            if (damId.HasValue)
            {
                var dam = await horses.GetByIdAsync(damId.Value, cancellationToken)
                    ?? throw new ArgumentException($"Мать id={damId} не найдена.");
                if (dam.Sex != HorseSex.Mare)
                    throw new ArgumentException("Мать должна быть кобылой (Mare).");
            }

            if (sireId.HasValue && damId.HasValue && sireId == damId)
                throw new ArgumentException("Отец и мать не могут быть одной и той же записью.");

            var horse = new Horse
            {
                Name = name,
                Category = category,
                Sex = sex,
                Breed = breed,
                Color = color,
                DateOfBirth = dateOfBirth,
                RegistrationNumber = registrationNumber,
                OwnerClientId = ownerClientId,
                SireId = sireId,
                DamId = damId,
                Notes = notes,
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            var created = await horses.AddAsync(horse, cancellationToken);

            // Перечитываем с навигацией для карточки
            var full = await horses.GetByIdAsync(created.Id, cancellationToken)
                ?? created;
            return HorseCardDto.From(full);
        }

        public async Task<HorseCardDto?> UpdateAsync(
            int id,
            string name,
            HorseCategory category,
            HorseSex sex,
            string breed,
            string color,
            DateOnly? dateOfBirth,
            string? registrationNumber,
            int? ownerClientId,
            int? sireId,
            int? damId,
            string notes,
            CancellationToken cancellationToken = default)
        {
            var horse = await horses.GetTrackedByIdAsync(id, cancellationToken);
            if (horse is null)
                return null;

            name = (name ?? "").Trim();
            breed = (breed ?? "").Trim();
            color = (color ?? "").Trim();
            registrationNumber = string.IsNullOrWhiteSpace(registrationNumber)
                ? null
                : registrationNumber.Trim();
            notes = (notes ?? "").Trim();

            if (string.IsNullOrEmpty(name))
                throw new ArgumentException("Укажите кличку.");
            if (string.IsNullOrEmpty(breed))
                throw new ArgumentException("Укажите породу.");
            if (string.IsNullOrEmpty(color))
                throw new ArgumentException("Укажите масть.");

            if (category == HorseCategory.Ancestor)
                throw new ArgumentException("Категорию Ancestor через реестр не выставляем.");

            if (category == HorseCategory.OwnStallion && ownerClientId.HasValue)
                throw new ArgumentException("У собственного жеребца ранчо не должно быть владельца-клиента.");

            if (category is HorseCategory.ManagedStallion or HorseCategory.ClientHorse
                && !ownerClientId.HasValue)
                throw new ArgumentException("Для этой категории укажите владельца-клиента.");

            if (ownerClientId.HasValue)
            {
                var allClients = await clients.ListAsync(cancellationToken);
                if (allClients.All(c => c.Id != ownerClientId.Value))
                    throw new ArgumentException($"Клиент id={ownerClientId} не найден.");
            }

            if (sireId.HasValue)
            {
                if (sireId.Value == id)
                    throw new ArgumentException("Лошадь не может быть отцом самой себе.");
                var sire = await horses.GetByIdAsync(sireId.Value, cancellationToken)
                    ?? throw new ArgumentException($"Отец id={sireId} не найден.");
                if (sire.Sex != HorseSex.Stallion)
                    throw new ArgumentException("Отец должен быть жеребцом (Stallion).");
            }

            if (damId.HasValue)
            {
                if (damId.Value == id)
                    throw new ArgumentException("Лошадь не может быть матерью самой себе.");
                var dam = await horses.GetByIdAsync(damId.Value, cancellationToken)
                    ?? throw new ArgumentException($"Мать id={damId} не найдена.");
                if (dam.Sex != HorseSex.Mare)
                    throw new ArgumentException("Мать должна быть кобылой (Mare).");
            }

            if (sireId.HasValue && damId.HasValue && sireId == damId)
                throw new ArgumentException("Отец и мать не могут быть одной и той же записью.");

            horse.Name = name;
            horse.Category = category;
            horse.Sex = sex;
            horse.Breed = breed;
            horse.Color = color;
            horse.DateOfBirth = dateOfBirth;
            horse.RegistrationNumber = registrationNumber;
            horse.OwnerClientId = ownerClientId;
            horse.SireId = sireId;
            horse.DamId = damId;
            horse.Notes = notes;

            await horses.UpdateAsync(horse, cancellationToken);

            var full = await horses.GetByIdAsync(id, cancellationToken);
            return full is null ? null : HorseCardDto.From(full);
        }

        public async Task<bool> DeactivateAsync(int id, CancellationToken cancellationToken = default)
        {
            var horse = await horses.GetTrackedByIdAsync(id, cancellationToken);
            if (horse is null)
                return false;

            if (!horse.IsActive)
                return true; // уже не в реестре

            horse.IsActive = false;
            await horses.UpdateAsync(horse, cancellationToken);
            return true;
        }

        public async Task SetImageAsync(
            int horseId,
            Stream content,
            string contentType,
            CancellationToken ct = default)
        {
            var horse = await horses.GetTrackedByIdAsync(horseId, ct)
                ?? throw new KeyNotFoundException($"Horse {horseId} not found.");

            var fileName = await imageStorage.SaveAsync(horseId, content, contentType, ct);
            horse.ImageFileName = fileName;
            await horses.UpdateAsync(horse, ct);
        }

        public async Task<(Stream Stream, string ContentType)?> GetImageAsync(
            int horseId,
            CancellationToken ct = default)
        {
            var horse = await horses.GetByIdAsync(horseId, ct);
            if (horse?.ImageFileName is null)
                return null;

            return await imageStorage.OpenReadAsync(horse.ImageFileName, ct);
        }

        public async Task<bool> DeleteImageAsync(int horseId, CancellationToken ct = default)
        {
            var horse = await horses.GetTrackedByIdAsync(horseId, ct);
            if (horse is null)
                return false;

            if (!string.IsNullOrEmpty(horse.ImageFileName))
            {
                await imageStorage.DeleteAsync(horse.ImageFileName, ct);
                horse.ImageFileName = null;
                await horses.UpdateAsync(horse, ct);
            }

            return true;
        }

        /// <summary>
        /// Открытое размещение — то же правило, что у карточки: LeftOn пустой,
        /// при нескольких записях берётся последняя по дате прибытия и id.
        /// </summary>
        private static HorsePlacement? OpenPlacement(Horse horse) =>
            horse.Placements
                .Where(p => p.LeftOn is null)
                .OrderByDescending(p => p.ArrivedOn)
                .ThenByDescending(p => p.Id)
                .FirstOrDefault();
    }
}