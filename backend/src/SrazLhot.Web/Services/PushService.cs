using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using SrazLhot.Web.Data.Entities;

namespace SrazLhot.Web.Services;

/// <summary>Odesílá push notifikace přes FCM na topic "all". Bez service accountu jen loguje.</summary>
public class PushService
{
    public const string Topic = "all";

    private readonly ILogger<PushService> _logger;

    public PushService(IConfiguration config, ILogger<PushService> logger)
    {
        _logger = logger;
        var path = config["Firebase:ServiceAccountPath"];
        if (string.IsNullOrWhiteSpace(path) || !File.Exists(path))
        {
            _logger.LogWarning("Firebase service account není nastaven – push notifikace jsou vypnuté");
            return;
        }

        if (FirebaseApp.DefaultInstance is null)
        {
            // Soubor musí být service account (typ "service_account"), jiný typ credentialu je chyba konfigurace.
            var credential = CredentialFactory.FromFile<ServiceAccountCredential>(path).ToGoogleCredential();
            FirebaseApp.Create(new AppOptions { Credential = credential });
        }
        Enabled = true;
    }

    public bool Enabled { get; }

    /// <summary>Pošle notifikaci k aktualitě. Vrací message id z FCM, nebo null když je push vypnutý.</summary>
    public async Task<string?> SendNewsAsync(NewsItem news, CancellationToken ct = default)
    {
        if (!Enabled)
        {
            _logger.LogWarning("Push vypnutý, neodesílám: {Title}", news.Title);
            return null;
        }

        var message = new Message
        {
            Topic = Topic,
            Notification = new Notification
            {
                Title = news.Title,
                Body = Preview(news.Body),
            },
            Data = new Dictionary<string, string>
            {
                ["type"] = "news",
                ["id"] = news.Id.ToString(),
            },
            Android = new AndroidConfig { Priority = Priority.High },
            Apns = new ApnsConfig { Aps = new Aps { Sound = "default" } },
        };

        var id = await FirebaseMessaging.DefaultInstance.SendAsync(message, ct);
        _logger.LogInformation("Push odeslán ({Id}): {Title}", id, news.Title);
        return id;
    }

    /// <summary>Text bez základních markdown značek a odřádkování, max 160 znaků.</summary>
    private static string Preview(string markdown)
    {
        var text = markdown
            .Replace("**", "").Replace("__", "").Replace("*", "").Replace("_", "").Replace("#", "")
            .Replace("\r", "").Replace("\n", " ").Trim();
        while (text.Contains("  ")) text = text.Replace("  ", " ");
        return text.Length <= 160 ? text : text[..157] + "…";
    }
}
