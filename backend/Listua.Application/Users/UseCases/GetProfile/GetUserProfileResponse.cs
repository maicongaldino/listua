using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.Users.UseCases.GetProfile;

public sealed record GetUserProfileResponse(
    bool Found,
    Guid? Id,
    string? DisplayName,
    string? AvatarUrl,
    string? AuthProvider,
    string? ThemePreference,
    bool ReducedMotion,
    bool NotificationsEnabled) : IResponse;
