using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;
using Listua.Domain.ValueObjects;

namespace Listua.Application.ShoppingLists.UseCases.AddItem;

public sealed class AddShoppingItemHandler(IShoppingListRepository repository)
    : IHandler<AddShoppingItemCommand, AddShoppingItemResponse>
{
    public async Task<AddShoppingItemResponse> HandleAsync(
        AddShoppingItemCommand command,
        CancellationToken cancellationToken = default)
    {
        var list = await repository.GetByIdAsync(command.ShoppingListId, cancellationToken);
        if (list is null)
            return new AddShoppingItemResponse(false, null, null, 0, string.Empty, null);

        if (!list.HasAccess(command.AddedByAuthUserId, command.ShareCode))
            return new AddShoppingItemResponse(false, null, null, 0, string.Empty, null, Forbidden: true);

        var price = command.EstimatedPrice.HasValue ? Money.Create(command.EstimatedPrice.Value) : (Money?)null;
        var item = list.AddItem(
            command.Name,
            Quantity.Create(command.Quantity, command.Unit),
            command.Notes,
            price,
            command.PhotoUrl,
            command.Barcode,
            command.AddedBy,
            command.AddedByAuthUserId);

        await repository.UpdateAsync(list, cancellationToken);

        return new AddShoppingItemResponse(true, item.Id, item.Name, item.QuantityValue, item.Unit, item.EstimatedPrice);
    }
}
