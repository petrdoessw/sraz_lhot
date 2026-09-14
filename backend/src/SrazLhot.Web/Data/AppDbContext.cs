using Microsoft.EntityFrameworkCore;
using SrazLhot.Web.Data.Entities;

namespace SrazLhot.Web.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<Artist> Artists => Set<Artist>();
    public DbSet<ProgramItem> ProgramItems => Set<ProgramItem>();
    public DbSet<NewsItem> NewsItems => Set<NewsItem>();
    public DbSet<InfoPage> InfoPages => Set<InfoPage>();
    public DbSet<EventSettings> EventSettings => Set<EventSettings>();
    public DbSet<PublishedBundle> PublishedBundles => Set<PublishedBundle>();
    public DbSet<AdminUser> AdminUsers => Set<AdminUser>();

    protected override void ConfigureConventions(ModelConfigurationBuilder configurationBuilder)
    {
        // Všechny časy v DB jsou místní čas Europe/Prague bez zóny.
        // Na offset se převádí až při generování bundlu (viz EventTime).
        configurationBuilder.Properties<DateTime>().HaveColumnType("timestamp without time zone");
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Artist>(e =>
        {
            e.Property(a => a.Name).HasMaxLength(200);
            e.Property(a => a.Description).HasMaxLength(4000);
            e.Property(a => a.PhotoFile).HasMaxLength(200);
            e.OwnsMany(a => a.Links, b => b.ToJson());
            e.HasIndex(a => a.SortOrder);
        });

        modelBuilder.Entity<ProgramItem>(e =>
        {
            e.Property(p => p.Title).HasMaxLength(200);
            e.Property(p => p.Place).HasMaxLength(100);
            e.Property(p => p.Description).HasMaxLength(4000);
            e.HasOne(p => p.Artist)
                .WithMany(a => a.ProgramItems)
                .HasForeignKey(p => p.ArtistId)
                .OnDelete(DeleteBehavior.SetNull);
            e.HasIndex(p => p.StartsAt);
        });

        modelBuilder.Entity<NewsItem>(e =>
        {
            e.Property(n => n.Title).HasMaxLength(200);
            e.Property(n => n.Body).HasMaxLength(20000);
            e.HasIndex(n => n.PublishedAt);
        });

        modelBuilder.Entity<InfoPage>(e =>
        {
            e.Property(p => p.Title).HasMaxLength(200);
            e.Property(p => p.Body).HasMaxLength(50000);
        });

        modelBuilder.Entity<EventSettings>(e =>
        {
            e.Property(s => s.EventName).HasMaxLength(200);
            e.Property(s => s.MapImageFile).HasMaxLength(200);
            e.Property(s => s.MinAppVersion).HasMaxLength(20);
            e.Property(s => s.ContactEmail).HasMaxLength(200);
        });

        modelBuilder.Entity<PublishedBundle>(e =>
        {
            e.Property(b => b.Json).HasColumnType("jsonb");
            e.Property(b => b.PublishedBy).HasMaxLength(100);
            e.HasIndex(b => b.Version).IsUnique();
        });

        modelBuilder.Entity<AdminUser>(e =>
        {
            e.Property(u => u.Username).HasMaxLength(100);
            e.Property(u => u.PasswordHash).HasMaxLength(500);
            e.HasIndex(u => u.Username).IsUnique();
        });
    }
}
