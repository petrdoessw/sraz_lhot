namespace SrazLhot.Web.Services;

/// <summary>
/// Všechny časy v DB jsou místní čas akce (Europe/Prague) bez zóny.
/// Tady je jediné místo, kde se převádí na offset pro API a kde se bere „teď“.
/// </summary>
public static class EventTime
{
    public static readonly TimeZoneInfo Zone = TimeZoneInfo.FindSystemTimeZoneById("Europe/Prague");

    /// <summary>Aktuální místní čas akce (Kind = Unspecified, jak ho ukládáme do DB).</summary>
    public static DateTime Now =>
        DateTime.SpecifyKind(TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, Zone), DateTimeKind.Unspecified);

    /// <summary>Místní čas z DB → DateTimeOffset se správným offsetem (letní/zimní).</summary>
    public static DateTimeOffset ToOffset(DateTime local)
    {
        var unspecified = DateTime.SpecifyKind(local, DateTimeKind.Unspecified);
        return new DateTimeOffset(unspecified, Zone.GetUtcOffset(unspecified));
    }

    public static DateTimeOffset? ToOffset(DateTime? local) => local is null ? null : ToOffset(local.Value);
}
