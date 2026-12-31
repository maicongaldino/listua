using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Delete;

public sealed record DeleteShoppingListCommand(Guid ListId, string? AuthUserId = null) : ICommand;
