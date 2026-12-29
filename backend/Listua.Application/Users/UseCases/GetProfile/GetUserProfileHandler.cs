using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;

namespace Listua.Application.Users.UseCases.GetProfile;

public sealed record GetUserProfileCommand(string AuthUserId) : ICommand;

public sealed record GetUserProfileResponse(
    bool Found,
    Guid? Id,
    string? DisplayName,
    string? AvatarUrl,
    string? AuthProvider,
    string? ThemePreference,
    bool ReducedMotion,
    bool NotificationsEnabled) : IResponse;

public sealed class GetUserProfileHandler(IUserProfileRepository repository)
    : IHandler<GetUserProfileCommand, GetUserProfileResponse>
{
    public async Task<GetUserProfileResponse> HandleAsync(
        GetUserProfileCommand command,
        CancellationToken cancellationToken = default)
    {
        var profile = await repository.GetByAuthUserIdAsync(command.AuthUserId, cancellationToken);
        if (profile is null)
            return new GetUserProfileResponse(false, null, null, null, null, null, false, true);

        return new GetUserProfileResponse(
            true,
            profile.Id,
            profile.DisplayName,
            profile.AvatarUrl,
            profile.AuthProvider,
            profile.ThemePreference,
            profile.ReducedMotion,
            profile.NotificationsEnabled);
    }
}
