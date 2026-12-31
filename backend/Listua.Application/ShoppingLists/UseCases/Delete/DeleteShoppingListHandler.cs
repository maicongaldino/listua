using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;

namespace Listua.Application.ShoppingLists.UseCases.Delete;

public sealed class DeleteShoppingListHandler(IShoppingListRepository repository)
    : IHandler<DeleteShoppingListCommand, DeleteShoppingListResponse>
{
    public async Task<DeleteShoppingListResponse> HandleAsync(
        DeleteShoppingListCommand command,
        CancellationToken cancellationToken = default)
    {
        var list = await repository.GetByIdAsync(command.ListId, cancellationToken);
        if (list is null)
            return new DeleteShoppingListResponse(false);

        if (!string.IsNullOrWhiteSpace(command.AuthUserId) && !list.IsOwnedBy(command.AuthUserId))
            return new DeleteShoppingListResponse(false, Forbidden: true);

        await repository.DeleteAsync(list, cancellationToken);
        return new DeleteShoppingListResponse(true);
    }
}
