using FluentValidation;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;
using Listua.Domain.ValueObjects;

namespace Listua.Application.ShoppingLists.UseCases.AddItem;

public sealed record AddShoppingItemCommand(
    Guid ShoppingListId,
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    string? Barcode) : ICommand;

public sealed record AddShoppingItemResponse(
    bool Found,
    Guid? ItemId,
    string? Name,
    decimal Quantity,
    string Unit,
    decimal? EstimatedPrice) : IResponse;

public sealed class AddShoppingItemValidator : AbstractValidator<AddShoppingItemCommand>
{
    public AddShoppingItemValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MaximumLength(120);
        RuleFor(x => x.Quantity).GreaterThan(0);
        RuleFor(x => x.Unit).NotEmpty().MaximumLength(20);
        RuleFor(x => x.EstimatedPrice).GreaterThanOrEqualTo(0).When(x => x.EstimatedPrice.HasValue);
    }
}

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

        var price = command.EstimatedPrice.HasValue ? Money.Create(command.EstimatedPrice.Value) : (Money?)null;
        var item = list.AddItem(
            command.Name,
            Quantity.Create(command.Quantity, command.Unit),
            command.Notes,
            price,
            command.PhotoUrl,
            command.Barcode);

        await repository.UpdateAsync(list, cancellationToken);

        return new AddShoppingItemResponse(true, item.Id, item.Name, item.QuantityValue, item.Unit, item.EstimatedPrice);
    }
}
