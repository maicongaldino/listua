using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.Users.UseCases.UpsertProfile;

public sealed record UpsertUserProfileCommand(
    string AuthUserId,
    string DisplayName,
    string? Email,
    string AuthProvider,
    string? AvatarUrl,
    string? ThemePreference,
    bool? ReducedMotion,
    bool? NotificationsEnabled,
    string? AcceptedTermsVersion) : ICommand;
