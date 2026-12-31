using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.JoinByShareCode;

public sealed record JoinShoppingListCommand(
    string ShareCode,
    string DisplayName,
    string? AuthUserId = null) : ICommand;
