using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace Application.Abstractions;
public interface IHorseImageStorage
{
    /// <summary>Сохранить поток; вернуть имя файла для записи в БД.</summary>
    Task<string> SaveAsync(int horseId, Stream content, string contentType, CancellationToken ct = default);

    /// <summary>Открыть файл на чтение. null — файла нет.</summary>
    Task<(Stream Stream, string ContentType)?> OpenReadAsync(string fileName, CancellationToken ct = default);

    Task DeleteAsync(string fileName, CancellationToken ct = default);
}