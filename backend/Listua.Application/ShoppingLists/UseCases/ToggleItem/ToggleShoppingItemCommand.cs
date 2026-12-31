using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.ToggleItem;

public sealed record ToggleShoppingItemCommand(
    Guid ShoppingListId,
    Guid ItemId,
    string? ActorName,
    string? AuthUserId = null,
    string? ShareCode = null) : ICommand;
