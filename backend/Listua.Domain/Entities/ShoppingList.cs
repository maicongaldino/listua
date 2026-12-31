using Listua.Domain.ValueObjects;

namespace Listua.Domain.Entities;

public sealed class ShoppingList
{
    private readonly List<ShoppingItem> _items = [];
    private readonly List<ShoppingListParticipant> _participants = [];

    private ShoppingList() { }

    public ShoppingList(
        string title,
        string category,
        Money? budget = null,
        string? ownerName = null,
        string? ownerAuthUserId = null)
    {
        if (string.IsNullOrWhiteSpace(title))
            throw new ArgumentException("O título da lista é obrigatório.", nameof(title));

        Id = Guid.NewGuid();
        Title = title.Trim();
        Category = string.IsNullOrWhiteSpace(category) ? "Mercado" : category.Trim();
        BudgetAmount = budget?.Amount;
        OwnerName = string.IsNullOrWhiteSpace(ownerName) ? "Você" : ownerName.Trim();
        OwnerAuthUserId = string.IsNullOrWhiteSpace(ownerAuthUserId) ? null : ownerAuthUserId.Trim();
        ShareCodeValue = ShareCode.Generate().Value;
        IsCompleted = false;
        CreatedAtUtc = DateTimeOffset.UtcNow;
        UpdatedAtUtc = CreatedAtUtc;

        _participants.Add(new ShoppingListParticipant(Id, OwnerName, OwnerAuthUserId, "owner"));
    }

    public Guid Id { get; private set; }
    public string Title { get; private set; } = string.Empty;
    public string Category { get; private set; } = "Mercado";
    public decimal? BudgetAmount { get; private set; }
    public string OwnerName { get; private set; } = "Você";
    public string? OwnerAuthUserId { get; private set; }
    public string ShareCodeValue { get; private set; } = string.Empty;
    public bool IsCompleted { get; private set; }
    public DateTimeOffset CreatedAtUtc { get; private set; }
    public DateTimeOffset UpdatedAtUtc { get; private set; }

    public IReadOnlyCollection<ShoppingItem> Items => _items.AsReadOnly();
    public IReadOnlyCollection<ShoppingListParticipant> Participants => _participants.AsReadOnly();

    public bool IsOwnedBy(string? authUserId) =>
        string.IsNullOrWhiteSpace(OwnerAuthUserId)
        || string.Equals(OwnerAuthUserId, authUserId, StringComparison.Ordinal);

    public bool HasAccess(string? authUserId, string? shareCode = null)
    {
        if (string.IsNullOrWhiteSpace(OwnerAuthUserId))
            return true;

        if (!string.IsNullOrWhiteSpace(authUserId))
        {
            if (string.Equals(OwnerAuthUserId, authUserId, StringComparison.Ordinal))
                return true;

            if (_participants.Any(p => string.Equals(p.AuthUserId, authUserId, StringComparison.Ordinal)))
                return true;
        }

        if (!string.IsNullOrWhiteSpace(shareCode)
            && string.Equals(ShareCodeValue, shareCode.Trim(), StringComparison.OrdinalIgnoreCase))
        {
            return true;
        }

        return false;
    }

    public ShoppingListParticipant AddParticipant(
        string displayName,
        string? authUserId = null,
        string role = "participant")
    {
        var trimmedName = displayName.Trim();
        var trimmedAuthId = string.IsNullOrWhiteSpace(authUserId) ? null : authUserId.Trim();

        ShoppingListParticipant? existing = null;
        if (trimmedAuthId is not null)
        {
            existing = _participants.FirstOrDefault(p =>
                string.Equals(p.AuthUserId, trimmedAuthId, StringComparison.Ordinal));
        }
        existing ??= _participants.FirstOrDefault(p =>
            string.Equals(p.DisplayName, trimmedName, StringComparison.OrdinalIgnoreCase));

        if (existing is not null)
        {
            existing.UpdateDisplayName(trimmedName);
            return existing;
        }

        var participant = new ShoppingListParticipant(Id, trimmedName, trimmedAuthId, role);
        _participants.Add(participant);
        UpdatedAtUtc = DateTimeOffset.UtcNow;
        return participant;
    }

    public ShoppingItem AddItem(
        string name,
        Quantity quantity,
        string? notes = null,
        Money? estimatedPrice = null,
        string? photoUrl = null,
        string? barcode = null,
        string? addedBy = null,
        string? addedByAuthUserId = null)
    {
        var item = new ShoppingItem(
            Id,
            name,
            quantity,
            notes,
            estimatedPrice,
            photoUrl,
            barcode,
            addedBy,
            addedByAuthUserId);
        _items.Add(item);
        UpdatedAtUtc = DateTimeOffset.UtcNow;
        return item;
    }

    public ShoppingItem? ToggleItem(Guid itemId, string? actorName = null)
    {
        var item = _items.FirstOrDefault(i => i.Id == itemId);
        if (item is null) return null;

        item.TogglePurchased(actorName);
        IsCompleted = _items.Count > 0 && _items.All(i => i.IsPurchased);
        UpdatedAtUtc = DateTimeOffset.UtcNow;
        return item;
    }

    public bool RemoveItem(Guid itemId)
    {
        var item = _items.FirstOrDefault(i => i.Id == itemId);
        if (item is null) return false;

        _items.Remove(item);
        IsCompleted = _items.Count > 0 && _items.All(i => i.IsPurchased);
        UpdatedAtUtc = DateTimeOffset.UtcNow;
        return true;
    }

    public ShoppingItem? UpdateItem(
        Guid itemId,
        string name,
        Quantity quantity,
        string? notes = null,
        Money? estimatedPrice = null,
        string? photoUrl = null)
    {
        var item = _items.FirstOrDefault(i => i.Id == itemId);
        if (item is null) return null;

        item.UpdateDetails(name, quantity, notes, estimatedPrice, photoUrl);
        UpdatedAtUtc = DateTimeOffset.UtcNow;
        return item;
    }

    public void ResetPurchasedItems()
    {
        foreach (var item in _items)
            item.ResetPurchased();

        IsCompleted = false;
        UpdatedAtUtc = DateTimeOffset.UtcNow;
    }

    public ShoppingList Duplicate(string? newTitle = null, string? ownerAuthUserId = null, string? ownerName = null)
    {
        var budget = BudgetAmount.HasValue ? Money.Create(BudgetAmount.Value) : (Money?)null;
        var clone = new ShoppingList(
            newTitle ?? $"{Title} (Cópia)",
            Category,
            budget,
            string.IsNullOrWhiteSpace(ownerName) ? OwnerName : ownerName,
            string.IsNullOrWhiteSpace(ownerAuthUserId) ? OwnerAuthUserId : ownerAuthUserId);
        foreach (var item in _items)
        {
            var price = item.EstimatedPrice.HasValue ? Money.Create(item.EstimatedPrice.Value) : (Money?)null;
            clone.AddItem(item.Name, Quantity.Create(item.QuantityValue, item.Unit), item.Notes, price, item.PhotoUrl, item.Barcode);
        }
        return clone;
    }
}
