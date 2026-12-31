namespace Listua.Application.ShoppingLists.UseCases.GetAll;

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
    IReadOnlyList<ShoppingItemDto> Items,
    string OwnerName = "Você",
    string? OwnerAuthUserId = null,
    IReadOnlyList<ShoppingParticipantDto>? Participants = null);
