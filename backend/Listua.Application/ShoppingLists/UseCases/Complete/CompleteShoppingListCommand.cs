using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Complete;

public sealed record CompleteShoppingListCommand(
    Guid ListId,
    string? AuthUserId = null) : ICommand;
