using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using MudBlazor.Services;
using SrazLhot.Web.Api;
using SrazLhot.Web.Components;
using SrazLhot.Web.Data;
using SrazLhot.Web.Services;

var builder = WebApplication.CreateBuilder(args);

// Databáze – factory kvůli Blazor Server (jeden DbContext na operaci, ne na okruh).
// AddDbContextFactory registruje i scoped AppDbContext pro minimal API a inicializaci.
builder.Services.AddDbContextFactory<AppDbContext>(o =>
    o.UseNpgsql(builder.Configuration.GetConnectionString("Default")));

// Přihlášení do adminu – obyčejná cookie, uživatelé v tabulce AdminUser.
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(o =>
    {
        o.Cookie.Name = "srazlhot.admin";
        o.LoginPath = "/admin/login";
        o.ExpireTimeSpan = TimeSpan.FromDays(30);
        o.SlidingExpiration = true;
    });
builder.Services.AddAuthorization();
builder.Services.AddCascadingAuthenticationState();

builder.Services.AddScoped<AdminAuthService>();
builder.Services.AddScoped<MediaService>();
builder.Services.AddScoped<BundleBuilder>();
builder.Services.AddSingleton<PushService>();

builder.Services.AddMudServices();
builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents();

var app = builder.Build();

await DbInitializer.InitializeAsync(app.Services);

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
}
app.UseStatusCodePagesWithReExecute("/not-found", createScopeForStatusCodePages: true);

// TLS řeší Caddy před aplikací, proto tu není UseHttpsRedirection ani HSTS.
app.UseAuthentication();
app.UseAuthorization();
app.UseAntiforgery();

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));
app.MapPublicApi();

// Odhlášení – POST z formuláře v admin layoutu.
app.MapPost("/admin/logout", async (HttpContext ctx) =>
{
    await ctx.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
    return Results.Redirect("/admin/login");
}).RequireAuthorization();

// Obrázky: v produkci je servíruje Caddy přímo z volume, tohle je pro lokální vývoj
// a jako záloha (Caddy má přednost, protože sedí před aplikací).
var mediaRoot = app.Services.CreateScope().ServiceProvider.GetRequiredService<MediaService>().RootPath;
Directory.CreateDirectory(mediaRoot);
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(mediaRoot),
    RequestPath = "/media",
    OnPrepareResponse = ctx => ctx.Context.Response.Headers.CacheControl = "public, max-age=31536000, immutable",
});

app.MapStaticAssets();
app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode();

app.Run();
