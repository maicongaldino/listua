namespace Listua.API.Endpoints.Contracts;

public sealed record UpsertProfileRequest(
    string DisplayName,
    string? Email,
    string? AuthProvider,
    string? AvatarUrl,
    string? ThemePreference,
    bool? ReducedMotion,
    bool? NotificationsEnabled,
    string? AcceptedTermsVersion);
