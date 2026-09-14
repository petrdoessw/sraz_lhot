using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Formats.Jpeg;
using SixLabors.ImageSharp.Processing;

namespace SrazLhot.Web.Services;

public enum MediaKind
{
    /// <summary>Fotka umělce – max 1200 px.</summary>
    ArtistPhoto,
    /// <summary>Plánek areálu – max 4000 px, kvůli zoomu.</summary>
    Map,
}

/// <summary>Ukládá obrázky do složky /media (zmenšené, JPEG) a skládá jejich veřejné URL.</summary>
public class MediaService(IConfiguration config, IWebHostEnvironment env, ILogger<MediaService> logger)
{
    public string RootPath
    {
        get
        {
            var configured = config["Media:Path"] ?? "media";
            return Path.IsPathRooted(configured) ? configured : Path.Combine(env.ContentRootPath, configured);
        }
    }

    public string? PublicUrl(string? file) =>
        string.IsNullOrEmpty(file) ? null : $"{config["PublicBaseUrl"]?.TrimEnd('/')}/media/{file}";

    /// <summary>Zmenší, převede na JPEG a uloží. Vrací název souboru (bez cesty).</summary>
    public async Task<string> SaveImageAsync(Stream input, MediaKind kind, CancellationToken ct = default)
    {
        var (maxSize, prefix) = kind switch
        {
            MediaKind.Map => (4000, "mapa"),
            _ => (1200, "umelec"),
        };

        Directory.CreateDirectory(RootPath);
        var fileName = $"{prefix}-{Guid.NewGuid():N}"[..(prefix.Length + 13)] + ".jpg";

        using var image = await Image.LoadAsync(input, ct);
        image.Mutate(x => x.AutoOrient());
        if (image.Width > maxSize || image.Height > maxSize)
        {
            image.Mutate(x => x.Resize(new ResizeOptions
            {
                Mode = ResizeMode.Max,
                Size = new Size(maxSize, maxSize),
            }));
        }

        var fullPath = Path.Combine(RootPath, fileName);
        await image.SaveAsync(fullPath, new JpegEncoder { Quality = 85 }, ct);
        logger.LogInformation("Uložen obrázek {File} ({W}x{H})", fileName, image.Width, image.Height);
        return fileName;
    }

    public void Delete(string? file)
    {
        if (string.IsNullOrEmpty(file)) return;
        var path = Path.Combine(RootPath, Path.GetFileName(file));
        if (File.Exists(path)) File.Delete(path);
    }
}
