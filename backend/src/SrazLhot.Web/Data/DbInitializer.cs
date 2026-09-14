using Microsoft.EntityFrameworkCore;
using SrazLhot.Web.Data.Entities;
using SrazLhot.Web.Services;

namespace SrazLhot.Web.Data;

/// <summary>Při startu: migrace, řádek s nastavením, první admin z konfigurace (AdminSeed:*).</summary>
public static class DbInitializer
{
    public static async Task InitializeAsync(IServiceProvider services)
    {
        using var scope = services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var config = scope.ServiceProvider.GetRequiredService<IConfiguration>();
        var logger = scope.ServiceProvider.GetRequiredService<ILogger<AppDbContext>>();

        await db.Database.MigrateAsync();

        if (!await db.EventSettings.AnyAsync(s => s.Id == EventSettings.SingletonId))
        {
            db.EventSettings.Add(new EventSettings());
            await db.SaveChangesAsync();
            logger.LogInformation("Vytvořeno výchozí nastavení akce");
        }

        if (!await db.AdminUsers.AnyAsync())
        {
            var username = config["AdminSeed:Username"];
            var password = config["AdminSeed:Password"];
            if (string.IsNullOrWhiteSpace(username) || string.IsNullOrWhiteSpace(password))
            {
                logger.LogWarning("Žádný admin účet a AdminSeed:Username/Password není nastaven – do adminu se nikdo nepřihlásí");
            }
            else
            {
                var auth = scope.ServiceProvider.GetRequiredService<AdminAuthService>();
                await auth.CreateAsync(username, password);
                logger.LogInformation("Vytvořen první admin účet {User}", username);
            }
        }
    }
}
