using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;
using Listua.Domain.Services;

namespace Listua.Application.ShoppingLists.UseCases.ToggleItem;

public sealed class ToggleShoppingItemHandler(
    IShoppingListRepository repository,
    ShoppingProgressService progressService)
    : IHandler<ToggleShoppingItemCommand, ToggleShoppingItemResponse>
{
    public async Task<ToggleShoppingItemResponse> HandleAsync(
        ToggleShoppingItemCommand command,
        CancellationToken cancellationToken = default)
    {
        var list = await repository.GetByIdAsync(command.ShoppingListId, cancellationToken);
        if (list is null)
            return new ToggleShoppingItemResponse(false, null, false, false, 0);

        if (!list.HasAccess(command.AuthUserId, command.ShareCode))
            return new ToggleShoppingItemResponse(false, null, false, false, 0, Forbidden: true);

        var item = list.ToggleItem(command.ItemId, command.ActorName);
        if (item is null)
            return new ToggleShoppingItemResponse(false, null, false, false, 0);

        await repository.UpdateAsync(list, cancellationToken);
        var progress = progressService.Calculate(list);

        return new ToggleShoppingItemResponse(
            true,
            item.Id,
            item.IsPurchased,
            list.IsCompleted,
            progress.CompletionRatio);
    }
}
