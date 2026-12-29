namespace Listua.Domain.Entities;

/// Perfil mínimo aderente ao princípio da minimização da LGPD.
public sealed class UserProfile
{
    private UserProfile() { }

    public UserProfile(
        string authUserId,
        string displayName,
        string? email,
        string authProvider,
        string? avatarUrl = null,
        string? acceptedTermsVersion = null)
    {
        if (string.IsNullOrWhiteSpace(authUserId))
            throw new ArgumentException("O identificador de autenticação é obrigatório.", nameof(authUserId));

        if (string.IsNullOrWhiteSpace(displayName))
            throw new ArgumentException("O apelido é obrigatório.", nameof(displayName));

        Id = Guid.NewGuid();
        AuthUserId = authUserId.Trim();
        DisplayName = displayName.Trim();
        Email = string.IsNullOrWhiteSpace(email) ? null : email.Trim().ToLowerInvariant();
        AuthProvider = string.IsNullOrWhiteSpace(authProvider) ? "google" : authProvider.Trim().ToLowerInvariant();
        AvatarUrl = string.IsNullOrWhiteSpace(avatarUrl) ? null : avatarUrl.Trim();
        AcceptedTermsVersion = string.IsNullOrWhiteSpace(acceptedTermsVersion) ? "1.0" : acceptedTermsVersion.Trim();
        AcceptedTermsAtUtc = DateTimeOffset.UtcNow;
        ThemePreference = "dark";
        ReducedMotion = false;
        NotificationsEnabled = true;
        CreatedAtUtc = DateTimeOffset.UtcNow;
        UpdatedAtUtc = CreatedAtUtc;
    }

    public Guid Id { get; private set; }
    public string AuthUserId { get; private set; } = string.Empty;
    public string DisplayName { get; private set; } = string.Empty;
    public string? Email { get; private set; }
    public string AuthProvider { get; private set; } = "google";
    public string? AvatarUrl { get; private set; }
    public string AcceptedTermsVersion { get; private set; } = "1.0";
    public DateTimeOffset AcceptedTermsAtUtc { get; private set; }
    public string ThemePreference { get; private set; } = "dark";
    public bool ReducedMotion { get; private set; }
    public bool NotificationsEnabled { get; private set; }
    public DateTimeOffset CreatedAtUtc { get; private set; }
    public DateTimeOffset UpdatedAtUtc { get; private set; }

    public void UpdateProfile(
        string displayName,
        string? avatarUrl,
        string? themePreference = null,
        bool? reducedMotion = null,
        bool? notificationsEnabled = null)
    {
        if (string.IsNullOrWhiteSpace(displayName))
            throw new ArgumentException("O apelido é obrigatório.", nameof(displayName));

        DisplayName = displayName.Trim();
        AvatarUrl = string.IsNullOrWhiteSpace(avatarUrl) ? null : avatarUrl.Trim();

        if (!string.IsNullOrWhiteSpace(themePreference))
            ThemePreference = themePreference.Trim().ToLowerInvariant();

        if (reducedMotion.HasValue)
            ReducedMotion = reducedMotion.Value;

        if (notificationsEnabled.HasValue)
            NotificationsEnabled = notificationsEnabled.Value;

        UpdatedAtUtc = DateTimeOffset.UtcNow;
    }
}
