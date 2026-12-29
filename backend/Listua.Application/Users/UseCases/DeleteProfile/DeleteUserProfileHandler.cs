using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;

namespace Listua.Application.Users.UseCases.DeleteProfile;

public sealed record DeleteUserProfileCommand(string AuthUserId) : ICommand;

public sealed record DeleteUserProfileResponse(bool Deleted) : IResponse;

/// UseCase de exclusão definitiva de perfil e dados pessoais (LGPD Art. 18).
public sealed class DeleteUserProfileHandler(IUserProfileRepository repository)
    : IHandler<DeleteUserProfileCommand, DeleteUserProfileResponse>
{
    public async Task<DeleteUserProfileResponse> HandleAsync(
        DeleteUserProfileCommand command,
        CancellationToken cancellationToken = default)
    {
        var profile = await repository.GetByAuthUserIdAsync(command.AuthUserId, cancellationToken);
        if (profile is null)
            return new DeleteUserProfileResponse(false);

        await repository.DeleteAsync(profile, cancellationToken);
        return new DeleteUserProfileResponse(true);
    }
}
