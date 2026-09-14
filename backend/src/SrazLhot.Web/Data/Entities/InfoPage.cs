namespace SrazLhot.Web.Data.Entities;

public class InfoPage
{
    public int Id { get; set; }
    public string Title { get; set; } = "";
    /// <summary>Markdown.</summary>
    public string Body { get; set; } = "";
    public int SortOrder { get; set; }
}
