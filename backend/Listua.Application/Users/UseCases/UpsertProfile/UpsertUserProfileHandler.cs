using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Entities;
using Listua.Domain.Interfaces;

namespace Listua.Application.Users.UseCases.UpsertProfile;

public sealed class UpsertUserProfileHandler(IUserProfileRepository repository)
    : IHandler<UpsertUserProfileCommand, UpsertUserProfileResponse>
{
    public async Task<UpsertUserProfileResponse> HandleAsync(
        UpsertUserProfileCommand command,
        CancellationToken cancellationToken = default)
    {
        var existing = await repository.GetByAuthUserIdAsync(command.AuthUserId, cancellationToken);
        if (existing is null)
        {
            var created = new UserProfile(
                command.AuthUserId,
                command.DisplayName,
                command.Email,
                command.AuthProvider,
                command.AvatarUrl,
                command.AcceptedTermsVersion);

            if (command.ThemePreference is not null || command.ReducedMotion.HasValue || command.NotificationsEnabled.HasValue)
            {
                created.UpdateProfile(
                    command.DisplayName,
                    command.AvatarUrl,
                    command.ThemePreference,
                    command.ReducedMotion,
                    command.NotificationsEnabled);
            }

            await repository.AddAsync(created, cancellationToken);
            return Map(created);
        }

        existing.UpdateProfile(
            command.DisplayName,
            command.AvatarUrl,
            command.ThemePreference,
            command.ReducedMotion,
            command.NotificationsEnabled);

        await repository.UpdateAsync(existing, cancellationToken);
        return Map(existing);
    }

    private static UpsertUserProfileResponse Map(UserProfile p) =>
        new(p.Id, p.AuthUserId, p.DisplayName, p.AvatarUrl, p.AuthProvider, p.ThemePreference, p.ReducedMotion, p.NotificationsEnabled, p.AcceptedTermsVersion);
}
