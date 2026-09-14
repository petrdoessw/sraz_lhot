namespace SrazLhot.Web.Data.Entities;

public class Artist
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public string Description { get; set; } = "";
    /// <summary>Název souboru v /media (bez cesty), null = bez fotky.</summary>
    public string? PhotoFile { get; set; }
    public List<ArtistLink> Links { get; set; } = [];
    public int SortOrder { get; set; }

    public List<ProgramItem> ProgramItems { get; set; } = [];
}

/// <summary>Odkaz na profil umělce – ukládá se jako JSON pole v tabulce Artist.</summary>
public class ArtistLink
{
    /// <summary>spotify | bandzone | youtube | instagram | facebook | web</summary>
    public string Type { get; set; } = "web";
    public string Url { get; set; } = "";
}
