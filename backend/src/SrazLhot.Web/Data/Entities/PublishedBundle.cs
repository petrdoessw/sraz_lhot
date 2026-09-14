namespace SrazLhot.Web.Data.Entities;

/// <summary>Zveřejněný snapshot obsahu. Veřejné API čte výhradně odsud.</summary>
public class PublishedBundle
{
    public int Id { get; set; }
    public int Version { get; set; }
    public string Json { get; set; } = "";
    /// <summary>Místní čas Europe/Prague.</summary>
    public DateTime PublishedAt { get; set; }
    public string PublishedBy { get; set; } = "";
}
