namespace SrazLhot.Web.Api;

// Tvar JSONu, který stahuje mobilní appka. Nekompatibilní změna = zvednout MinAppVersion v nastavení.

public record BundleDto(
    int Version,
    DateTimeOffset PublishedAt,
    string MinAppVersion,
    EventDto Event,
    List<ProgramItemDto> Program,
    List<ArtistDto> Artists,
    List<InfoPageDto> InfoPages);

public record EventDto(
    string Name,
    DateOnly Start,
    DateOnly End,
    string? MapImageUrl,
    string ContactEmail);

public record ProgramItemDto(
    int Id,
    string Title,
    DateTimeOffset StartsAt,
    DateTimeOffset? EndsAt,
    string Place,
    int? ArtistId,
    string Description);

public record ArtistDto(
    int Id,
    string Name,
    string Description,
    string? PhotoUrl,
    List<LinkDto> Links);

public record LinkDto(string Type, string Url);

public record InfoPageDto(int Id, string Title, string Body);

public record NewsItemDto(int Id, string Title, string Body, DateTimeOffset PublishedAt);
