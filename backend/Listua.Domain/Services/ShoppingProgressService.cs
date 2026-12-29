using Listua.Domain.Entities;

namespace Listua.Domain.Services;

public sealed record ShoppingProgressSnapshot(
    int TotalItems,
    int PurchasedItems,
    double CompletionRatio,
    decimal EstimatedTotal,
    decimal PurchasedTotal);

public sealed class ShoppingProgressService
{
    public ShoppingProgressSnapshot Calculate(ShoppingList list)
    {
        var total = list.Items.Count;
        var purchased = list.Items.Count(i => i.IsPurchased);
        var ratio = total == 0 ? 0d : Math.Round((double)purchased / total, 4);
        var estimatedTotal = list.Items.Sum(i => (i.EstimatedPrice ?? 0m) * i.QuantityValue);
        var purchasedTotal = list.Items.Where(i => i.IsPurchased).Sum(i => (i.EstimatedPrice ?? 0m) * i.QuantityValue);

        return new ShoppingProgressSnapshot(total, purchased, ratio, decimal.Round(estimatedTotal, 2), decimal.Round(purchasedTotal, 2));
    }
}
