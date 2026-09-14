using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using SrazLhot.Web.Api;
using SrazLhot.Web.Data;
using SrazLhot.Web.Data.Entities;

namespace SrazLhot.Web.Services;

/// <summary>Skládá bundle z pracovních tabulek a ukládá ho jako zveřejněný snapshot.</summary>
public class BundleBuilder(IDbContextFactory<AppDbContext> dbFactory, MediaService media)
{
    public static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    /// <summary>Sestaví bundle z aktuálního (pracovního) stavu DB, ale neukládá ho.</summary>
    public async Task<BundleDto> BuildAsync(int version, DateTime publishedAt, CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);

        var settings = await db.EventSettings.AsNoTracking().SingleAsync(s => s.Id == EventSettings.SingletonId, ct);
        var artists = await db.Artists.AsNoTracking().OrderBy(a => a.SortOrder).ThenBy(a => a.Name).ToListAsync(ct);
        var program = await db.ProgramItems.AsNoTracking().OrderBy(p => p.StartsAt).ToListAsync(ct);
        var pages = await db.InfoPages.AsNoTracking().OrderBy(p => p.SortOrder).ThenBy(p => p.Title).ToListAsync(ct);

        return new BundleDto(
            Version: version,
            PublishedAt: EventTime.ToOffset(publishedAt),
            MinAppVersion: settings.MinAppVersion,
            Event: new EventDto(
                settings.EventName,
                settings.EventStart,
                settings.EventEnd,
                media.PublicUrl(settings.MapImageFile),
                settings.ContactEmail),
            Program: program.Select(p => new ProgramItemDto(
                p.Id, p.Title, EventTime.ToOffset(p.StartsAt), EventTime.ToOffset(p.EndsAt),
                p.Place, p.ArtistId, p.Description)).ToList(),
            Artists: artists.Select(a => new ArtistDto(
                a.Id, a.Name, a.Description, media.PublicUrl(a.PhotoFile),
                a.Links.Select(l => new LinkDto(l.Type, l.Url)).ToList())).ToList(),
            InfoPages: pages.Select(p => new InfoPageDto(p.Id, p.Title, p.Body)).ToList());
    }

    /// <summary>Zveřejní aktuální stav: nová verze = poslední + 1.</summary>
    public async Task<PublishedBundle> PublishAsync(string publishedBy, CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);

        var lastVersion = await db.PublishedBundles.MaxAsync(b => (int?)b.Version, ct) ?? 0;
        var now = EventTime.Now;
        var dto = await BuildAsync(lastVersion + 1, now, ct);

        var bundle = new PublishedBundle
        {
            Version = dto.Version,
            Json = JsonSerializer.Serialize(dto, JsonOptions),
            PublishedAt = now,
            PublishedBy = publishedBy,
        };
        db.PublishedBundles.Add(bundle);
        await db.SaveChangesAsync(ct);
        return bundle;
    }

    public async Task<PublishedBundle?> GetLatestAsync(CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);
        return await db.PublishedBundles.AsNoTracking().OrderByDescending(b => b.Version).FirstOrDefaultAsync(ct);
    }
}
