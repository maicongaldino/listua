using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Create;

public sealed record CreateShoppingListResponse(
    Guid Id,
    string Title,
    string Category,
    decimal? BudgetAmount,
    string ShareCode,
    DateTimeOffset CreatedAtUtc) : IResponse;
