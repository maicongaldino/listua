using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.GetAll;

public sealed record GetAllShoppingListsCommand : ICommand;

public sealed record ShoppingItemDto(
    Guid Id,
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    bool IsPurchased,
    string? PurchasedBy);

public sealed record ShoppingListSummaryDto(
    Guid Id,
    string Title,
    string Category,
    decimal? BudgetAmount,
    string ShareCode,
    bool IsCompleted,
    int TotalItems,
    int PurchasedItems,
    double CompletionRatio,
    decimal EstimatedTotal,
    decimal PurchasedTotal,
    IReadOnlyList<ShoppingItemDto> Items);

public sealed record GetAllShoppingListsResponse(IReadOnlyList<ShoppingListSummaryDto> Lists) : IResponse;
