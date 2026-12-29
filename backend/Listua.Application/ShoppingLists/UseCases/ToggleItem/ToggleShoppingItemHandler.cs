using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;
using Listua.Domain.Services;

namespace Listua.Application.ShoppingLists.UseCases.ToggleItem;

public sealed record ToggleShoppingItemCommand(
    Guid ShoppingListId,
    Guid ItemId,
    string? ActorName) : ICommand;

public sealed record ToggleShoppingItemResponse(
    bool Found,
    Guid? ItemId,
    bool IsPurchased,
    bool ListCompleted,
    double CompletionRatio) : IResponse;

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
