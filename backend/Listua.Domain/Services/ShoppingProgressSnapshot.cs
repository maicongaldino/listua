namespace Listua.Domain.Services;

public sealed record ShoppingProgressSnapshot(
    int TotalItems,
    int PurchasedItems,
    double CompletionRatio,
    decimal EstimatedTotal,
    decimal PurchasedTotal);
