namespace SrazLhot.Web.Data.Entities;

public class ProgramItem
{
    public int Id { get; set; }
    public string Title { get; set; } = "";
    /// <summary>Místní čas Europe/Prague.</summary>
    public DateTime StartsAt { get; set; }
    public DateTime? EndsAt { get; set; }
    /// <summary>Volný text: „pódium“, „hřiště“, „u hospody“…</summary>
    public string Place { get; set; } = "";
    public string Description { get; set; } = "";

    public int? ArtistId { get; set; }
    public Artist? Artist { get; set; }
}
