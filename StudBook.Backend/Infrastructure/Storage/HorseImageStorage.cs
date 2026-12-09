using Application.Abstractions;
using Microsoft.Extensions.Configuration;

namespace Infrastructure.Storage;

public class HorseImageStorage : IHorseImageStorage
{
    private readonly string _root;

    private static readonly HashSet<string> AllowedContentTypes = new(StringComparer.OrdinalIgnoreCase)
    {
        "image/jpeg",
        "image/png",
        "image/webp",
        "image/gif"
    };

    private static readonly Dictionary<string, string> ExtByContentType = new(StringComparer.OrdinalIgnoreCase)
    {
        ["image/jpeg"] = ".jpg",
        ["image/png"] = ".png",
        ["image/webp"] = ".webp",
        ["image/gif"] = ".gif"
    };

    public HorseImageStorage(IConfiguration config)
    {
        _root = config["Storage:HorseImagesPath"]
            ?? Path.Combine(AppContext.BaseDirectory, "data", "horse-images");
        Directory.CreateDirectory(_root);
    }

    public async Task<string> SaveAsync(
        int horseId,
        Stream content,
        string contentType,
        CancellationToken ct = default)
    {
        if (!AllowedContentTypes.Contains(contentType))
            throw new ArgumentException("Допустимы только JPEG, PNG, WebP, GIF.");

        // лимит ~5 МБ
        const long maxBytes = 5 * 1024 * 1024;
        if (content.CanSeek && content.Length > maxBytes)
            throw new ArgumentException("Размер файла не должен превышать 5 МБ.");

        var ext = ExtByContentType[contentType];
        var fileName = $"{horseId}{ext}";
        var path = Path.Combine(_root, fileName);

        // удалить старые варианты с другим расширением
        foreach (var old in Directory.EnumerateFiles(_root, $"{horseId}.*"))
        {
            if (!string.Equals(old, path, StringComparison.OrdinalIgnoreCase))
                File.Delete(old);
        }

        await using var fs = File.Create(path);
        await content.CopyToAsync(fs, ct);
        return fileName;
    }

    public Task<(Stream Stream, string ContentType)?> OpenReadAsync(
        string fileName,
        CancellationToken ct = default)
    {
        // защита от path traversal
        if (string.IsNullOrWhiteSpace(fileName)
            || fileName.Contains("..")
            || fileName.Contains('/')
            || fileName.Contains('\\'))
            return Task.FromResult<(Stream, string)?>(null);

        var path = Path.Combine(_root, fileName);
        if (!File.Exists(path))
            return Task.FromResult<(Stream, string)?>(null);

        var ext = Path.GetExtension(fileName).ToLowerInvariant();
        var contentType = ext switch
        {
            ".jpg" or ".jpeg" => "image/jpeg",
            ".png" => "image/png",
            ".webp" => "image/webp",
            ".gif" => "image/gif",
            _ => "application/octet-stream"
        };

        Stream stream = File.OpenRead(path);
        return Task.FromResult<(Stream, string)?>((stream, contentType));
    }

    public Task DeleteAsync(string fileName, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(fileName)
            || fileName.Contains("..")
            || fileName.Contains('/')
            || fileName.Contains('\\'))
            return Task.CompletedTask;

        var path = Path.Combine(_root, fileName);
        if (File.Exists(path))
            File.Delete(path);

        return Task.CompletedTask;
    }
}