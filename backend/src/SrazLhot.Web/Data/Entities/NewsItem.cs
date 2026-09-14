namespace SrazLhot.Web.Data.Entities;

public class NewsItem
{
    public int Id { get; set; }
    public string Title { get; set; } = "";
    /// <summary>Markdown.</summary>
    public string Body { get; set; } = "";
    /// <summary>Místní čas Europe/Prague.</summary>
    public DateTime PublishedAt { get; set; }
    /// <summary>Kdy byl odeslán push; null = neodesláno.</summary>
    public DateTime? PushSentAt { get; set; }
}
