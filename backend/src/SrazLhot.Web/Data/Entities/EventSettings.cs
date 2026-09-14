namespace SrazLhot.Web.Data.Entities;

/// <summary>Jediný řádek (Id = 1) s nastavením akce.</summary>
public class EventSettings
{
    public const int SingletonId = 1;

    public int Id { get; set; } = SingletonId;
    public string EventName { get; set; } = "Sraz Lhot a Lehot 2027";
    public DateOnly EventStart { get; set; } = new(2027, 7, 1);
    public DateOnly EventEnd { get; set; } = new(2027, 7, 4);
    /// <summary>Název souboru plánku v /media, null = bez plánku.</summary>
    public string? MapImageFile { get; set; }
    /// <summary>Minimální verze appky (semver), starší zobrazí výzvu k aktualizaci.</summary>
    public string MinAppVersion { get; set; } = "1.0.0";
    public string ContactEmail { get; set; } = "";
}
