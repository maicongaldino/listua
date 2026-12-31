using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;
using Listua.Domain.ValueObjects;

namespace Listua.Application.ShoppingLists.UseCases.UpdateItem;

public sealed class UpdateShoppingItemHandler(IShoppingListRepository repository)
    : IHandler<UpdateShoppingItemCommand, UpdateShoppingItemResponse>
{
    public async Task<UpdateShoppingItemResponse> HandleAsync(
        UpdateShoppingItemCommand command,
        CancellationToken cancellationToken = default)
    {
        var list = await repository.GetByIdAsync(command.ShoppingListId, cancellationToken);
        if (list is null)
            return new UpdateShoppingItemResponse(false, null, null, 0, string.Empty, null, null);

        if (!list.HasAccess(command.AuthUserId))
            return new UpdateShoppingItemResponse(false, null, null, 0, string.Empty, null, null, Forbidden: true);

        var price = command.EstimatedPrice.HasValue ? Money.Create(command.EstimatedPrice.Value) : (Money?)null;
        var updated = list.UpdateItem(
            command.ItemId,
            command.Name,
            Quantity.Create(command.Quantity, command.Unit),
            command.Notes,
            price,
            command.PhotoUrl);

        if (updated is null)
            return new UpdateShoppingItemResponse(false, null, null, 0, string.Empty, null, null);

        await repository.UpdateAsync(list, cancellationToken);

        return new UpdateShoppingItemResponse(
            true,
            updated.Id,
            updated.Name,
            updated.QuantityValue,
            updated.Unit,
            updated.Notes,
            updated.EstimatedPrice);
    }
}
