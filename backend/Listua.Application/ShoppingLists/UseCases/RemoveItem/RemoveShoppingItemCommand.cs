using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.RemoveItem;

public sealed record RemoveShoppingItemCommand(Guid ListId, Guid ItemId, string? AuthUserId = null) : ICommand;
