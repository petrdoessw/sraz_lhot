using Microsoft.EntityFrameworkCore;
using Microsoft.Net.Http.Headers;
using SrazLhot.Web.Data;
using SrazLhot.Web.Services;

namespace SrazLhot.Web.Api;

/// <summary>Veřejné, neautentizované, read-only API pro mobilní appku.</summary>
public static class PublicApi
{
    public static IEndpointRouteBuilder MapPublicApi(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1");

        // Celý obsah (kromě aktualit) v jednom JSONu – viz PLAN.md, „bundle“.
        group.MapGet("/bundle", async (HttpContext ctx, BundleBuilder bundles, CancellationToken ct) =>
        {
            var latest = await bundles.GetLatestAsync(ct);
            if (latest is null)
            {
                return Results.Problem(statusCode: 404, title: "Zatím nebylo nic zveřejněno.");
            }

            var etag = new EntityTagHeaderValue($"\"v{latest.Version}\"");
            ctx.Response.Headers.CacheControl = "public, max-age=300";
            ctx.Response.Headers.ETag = etag.ToString();

            var ifNoneMatch = ctx.Request.GetTypedHeaders().IfNoneMatch;
            if (ifNoneMatch?.Any(t => t.Compare(etag, useStrongComparison: false)) == true)
            {
                return Results.StatusCode(StatusCodes.Status304NotModified);
            }

            return Results.Content(latest.Json, "application/json; charset=utf-8");
        });

        // Aktuality se čtou živě – nejsou součástí bundlu.
        group.MapGet("/news", async (HttpContext ctx, IDbContextFactory<AppDbContext> dbFactory, CancellationToken ct) =>
        {
            await using var db = await dbFactory.CreateDbContextAsync(ct);
            var now = EventTime.Now;
            var items = await db.NewsItems.AsNoTracking()
                .Where(n => n.PublishedAt <= now)
                .OrderByDescending(n => n.PublishedAt)
                .Take(50)
                .ToListAsync(ct);

            ctx.Response.Headers.CacheControl = "public, max-age=60";
            return Results.Json(
                items.Select(n => new NewsItemDto(n.Id, n.Title, n.Body, EventTime.ToOffset(n.PublishedAt))),
                BundleBuilder.JsonOptions);
        });

        return app;
    }
}
