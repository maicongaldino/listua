using Listua.Domain.ValueObjects;

namespace Listua.Domain.Entities;

public sealed class ShoppingItem
{
    private ShoppingItem() { }

    public ShoppingItem(
        Guid shoppingListId,
        string name,
        Quantity quantity,
        string? notes = null,
        Money? estimatedPrice = null,
        string? photoUrl = null,
        string? barcode = null,
        string? addedBy = null,
        string? addedByAuthUserId = null)
    {
        if (string.IsNullOrWhiteSpace(name))
            throw new ArgumentException("O nome do produto é obrigatório.", nameof(name));

        Id = Guid.NewGuid();
        ShoppingListId = shoppingListId;
        Name = name.Trim();
        QuantityValue = quantity.Value;
        Unit = quantity.Unit;
        Notes = string.IsNullOrWhiteSpace(notes) ? null : notes.Trim();
        EstimatedPrice = estimatedPrice?.Amount;
        PhotoUrl = string.IsNullOrWhiteSpace(photoUrl) ? null : photoUrl.Trim();
        Barcode = string.IsNullOrWhiteSpace(barcode) ? null : barcode.Trim();
        AddedBy = string.IsNullOrWhiteSpace(addedBy) ? null : addedBy.Trim();
        AddedByAuthUserId = string.IsNullOrWhiteSpace(addedByAuthUserId) ? null : addedByAuthUserId.Trim();
        IsPurchased = false;
        CreatedAtUtc = DateTimeOffset.UtcNow;
    }

    public Guid Id { get; private set; }
    public Guid ShoppingListId { get; private set; }
    public string Name { get; private set; } = string.Empty;
    public decimal QuantityValue { get; private set; }
    public string Unit { get; private set; } = "un";
    public string? Notes { get; private set; }
    public decimal? EstimatedPrice { get; private set; }
    public string? PhotoUrl { get; private set; }
    public string? Barcode { get; private set; }
    public string? AddedBy { get; private set; }
    public string? AddedByAuthUserId { get; private set; }
    public bool IsPurchased { get; private set; }
    public string? PurchasedBy { get; private set; }
    public DateTimeOffset? PurchasedAtUtc { get; private set; }
    public DateTimeOffset CreatedAtUtc { get; private set; }

    public void TogglePurchased(string? actorName = null)
    {
        IsPurchased = !IsPurchased;
        PurchasedBy = IsPurchased ? actorName : null;
        PurchasedAtUtc = IsPurchased ? DateTimeOffset.UtcNow : null;
    }

    public void ResetPurchased()
    {
        IsPurchased = false;
        PurchasedBy = null;
        PurchasedAtUtc = null;
    }

    public void UpdateDetails(string name, Quantity quantity, string? notes, Money? estimatedPrice, string? photoUrl)
    {
        if (string.IsNullOrWhiteSpace(name))
            throw new ArgumentException("O nome do produto é obrigatório.", nameof(name));

        Name = name.Trim();
        QuantityValue = quantity.Value;
        Unit = quantity.Unit;
        Notes = string.IsNullOrWhiteSpace(notes) ? null : notes.Trim();
        EstimatedPrice = estimatedPrice?.Amount;
        PhotoUrl = string.IsNullOrWhiteSpace(photoUrl) ? null : photoUrl.Trim();
    }
}
