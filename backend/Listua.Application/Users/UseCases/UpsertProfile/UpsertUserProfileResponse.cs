using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.Users.UseCases.UpsertProfile;

public sealed record UpsertUserProfileResponse(
    Guid Id,
    string AuthUserId,
    string DisplayName,
    string? AvatarUrl,
    string AuthProvider,
    string ThemePreference,
    bool ReducedMotion,
    bool NotificationsEnabled,
    string AcceptedTermsVersion) : IResponse;
