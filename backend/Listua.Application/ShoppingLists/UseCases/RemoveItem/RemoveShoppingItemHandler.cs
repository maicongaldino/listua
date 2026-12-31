using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;

namespace Listua.Application.ShoppingLists.UseCases.RemoveItem;

public sealed class RemoveShoppingItemHandler(IShoppingListRepository repository)
    : IHandler<RemoveShoppingItemCommand, RemoveShoppingItemResponse>
{
    public async Task<RemoveShoppingItemResponse> HandleAsync(
        RemoveShoppingItemCommand command,
        CancellationToken cancellationToken = default)
    {
        var list = await repository.GetByIdAsync(command.ListId, cancellationToken);
        if (list is null)
            return new RemoveShoppingItemResponse(false);

        if (!list.HasAccess(command.AuthUserId))
            return new RemoveShoppingItemResponse(false, Forbidden: true);

        var removed = list.RemoveItem(command.ItemId);
        if (!removed)
            return new RemoveShoppingItemResponse(false);

        await repository.UpdateAsync(list, cancellationToken);
        return new RemoveShoppingItemResponse(true);
    }
}
