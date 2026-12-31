using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Create;

public sealed record CreateShoppingListCommand(
    string Title,
    string Category,
    decimal? BudgetAmount,
    string? OwnerName,
    string? OwnerAuthUserId = null) : ICommand;
