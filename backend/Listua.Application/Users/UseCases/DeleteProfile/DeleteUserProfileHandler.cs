using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;

namespace Listua.Application.Users.UseCases.DeleteProfile;

/// UseCase de exclusão definitiva de perfil e dados pessoais (LGPD Art. 18).
public sealed class DeleteUserProfileHandler(
    IUserProfileRepository repository,
    IShoppingListRepository? shoppingListRepository = null,
    IShoppingHistoryRepository? shoppingHistoryRepository = null)
    : IHandler<DeleteUserProfileCommand, DeleteUserProfileResponse>
{
    public async Task<DeleteUserProfileResponse> HandleAsync(
        DeleteUserProfileCommand command,
        CancellationToken cancellationToken = default)
    {
        var profile = await repository.GetByAuthUserIdAsync(command.AuthUserId, cancellationToken);
        if (profile is null)
            return new DeleteUserProfileResponse(false);

        if (shoppingListRepository is not null)
            await shoppingListRepository.DeleteAllOwnedByUserAndRemoveParticipationsAsync(command.AuthUserId, cancellationToken);

        if (shoppingHistoryRepository is not null)
            await shoppingHistoryRepository.DeleteAllForUserAsync(command.AuthUserId, cancellationToken);

        await repository.DeleteAsync(profile, cancellationToken);
        return new DeleteUserProfileResponse(true);
    }
}
