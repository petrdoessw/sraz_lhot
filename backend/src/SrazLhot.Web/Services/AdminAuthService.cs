using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SrazLhot.Web.Data;
using SrazLhot.Web.Data.Entities;

namespace SrazLhot.Web.Services;

/// <summary>Správa admin účtů. Jen hashování hesel z Identity, ne celé ASP.NET Identity.</summary>
public class AdminAuthService(IDbContextFactory<AppDbContext> dbFactory)
{
    private static readonly PasswordHasher<AdminUser> Hasher = new();

    public async Task<AdminUser?> VerifyAsync(string username, string password, CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);
        var user = await db.AdminUsers.AsNoTracking()
            .FirstOrDefaultAsync(u => u.Username == username.Trim().ToLowerInvariant(), ct);
        if (user is null) return null;

        var result = Hasher.VerifyHashedPassword(user, user.PasswordHash, password);
        return result == PasswordVerificationResult.Failed ? null : user;
    }

    public async Task<AdminUser> CreateAsync(string username, string password, CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);
        var user = new AdminUser { Username = username.Trim().ToLowerInvariant() };
        user.PasswordHash = Hasher.HashPassword(user, password);
        db.AdminUsers.Add(user);
        await db.SaveChangesAsync(ct);
        return user;
    }

    public async Task SetPasswordAsync(int userId, string password, CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);
        var user = await db.AdminUsers.SingleAsync(u => u.Id == userId, ct);
        user.PasswordHash = Hasher.HashPassword(user, password);
        await db.SaveChangesAsync(ct);
    }

    public async Task DeleteAsync(int userId, CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);
        if (await db.AdminUsers.CountAsync(ct) <= 1)
        {
            throw new InvalidOperationException("Poslední admin účet nelze smazat.");
        }
        await db.AdminUsers.Where(u => u.Id == userId).ExecuteDeleteAsync(ct);
    }

    public async Task<List<AdminUser>> ListAsync(CancellationToken ct = default)
    {
        await using var db = await dbFactory.CreateDbContextAsync(ct);
        return await db.AdminUsers.AsNoTracking().OrderBy(u => u.Username).ToListAsync(ct);
    }
}
