using Listua.Domain.ValueObjects;

namespace Listua.Domain.Entities;

public sealed class ShoppingList
{
    private readonly List<ShoppingItem> _items = [];

    private ShoppingList() { }

    public ShoppingList(string title, string category, Money? budget = null, string? ownerName = null)
    {
        if (string.IsNullOrWhiteSpace(title))
            throw new ArgumentException("O título da lista é obrigatório.", nameof(title));

        Id = Guid.NewGuid();
        Title = title.Trim();
        Category = string.IsNullOrWhiteSpace(category) ? "Mercado" : category.Trim();
        BudgetAmount = budget?.Amount;
        OwnerName = string.IsNullOrWhiteSpace(ownerName) ? "Você" : ownerName.Trim();
        ShareCodeValue = ShareCode.Generate().Value;
        IsCompleted = false;
        CreatedAtUtc = DateTimeOffset.UtcNow;
        UpdatedAtUtc = CreatedAtUtc;
    }

    public Guid Id { get; private set; }
    public string Title { get; private set; } = string.Empty;
    public string Category { get; private set; } = "Mercado";
    public decimal? BudgetAmount { get; private set; }
    public string OwnerName { get; private set; } = "Você";
    public string ShareCodeValue { get; private set; } = string.Empty;
    public bool IsCompleted { get; private set; }
    public DateTimeOffset CreatedAtUtc { get; private set; }
    public DateTimeOffset UpdatedAtUtc { get; private set; }

    public IReadOnlyCollection<ShoppingItem> Items => _items.AsReadOnly();

    public ShoppingItem AddItem(
        string name,
        Quantity quantity,
        string? notes = null,
        Money? estimatedPrice = null,
        string? photoUrl = null,
        string? barcode = null)
    {
        var item = new ShoppingItem(Id, name, quantity, notes, estimatedPrice, photoUrl, barcode);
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

    public ShoppingList Duplicate(string? newTitle = null)
    {
        var budget = BudgetAmount.HasValue ? Money.Create(BudgetAmount.Value) : (Money?)null;
        var clone = new ShoppingList(newTitle ?? $"{Title} (Cópia)", Category, budget, OwnerName);
        foreach (var item in _items)
        {
            var price = item.EstimatedPrice.HasValue ? Money.Create(item.EstimatedPrice.Value) : (Money?)null;
            clone.AddItem(item.Name, Quantity.Create(item.QuantityValue, item.Unit), item.Notes, price, item.PhotoUrl, item.Barcode);
        }
        return clone;
    }
}
