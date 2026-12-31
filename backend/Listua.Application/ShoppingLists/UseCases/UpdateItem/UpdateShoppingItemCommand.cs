using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.UpdateItem;

public sealed record UpdateShoppingItemCommand(
    Guid ShoppingListId,
    Guid ItemId,
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    string? AuthUserId = null) : ICommand;
