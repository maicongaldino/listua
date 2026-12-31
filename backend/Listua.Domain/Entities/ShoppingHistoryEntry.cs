namespace Listua.Domain.Entities;

public sealed class ShoppingHistoryEntry
{
    private ShoppingHistoryEntry() { }

    public ShoppingHistoryEntry(
        Guid? sourceListId,
        string? ownerAuthUserId,
        string title,
        string category,
        decimal totalSpent,
        int itemsCount,
        string itemsJson)
    {
        if (string.IsNullOrWhiteSpace(title))
            throw new ArgumentException("O título do histórico é obrigatório.", nameof(title));

        Id = Guid.NewGuid();
        SourceListId = sourceListId;
        OwnerAuthUserId = string.IsNullOrWhiteSpace(ownerAuthUserId) ? null : ownerAuthUserId.Trim();
        Title = title.Trim();
        Category = string.IsNullOrWhiteSpace(category) ? "Mercado" : category.Trim();
        TotalSpent = Math.Max(0m, totalSpent);
        ItemsCount = Math.Max(0, itemsCount);
        ItemsJson = string.IsNullOrWhiteSpace(itemsJson) ? "[]" : itemsJson;
        CompletedAtUtc = DateTimeOffset.UtcNow;
    }

    public Guid Id { get; private set; }
    public Guid? SourceListId { get; private set; }
    public string? OwnerAuthUserId { get; private set; }
    public string Title { get; private set; } = string.Empty;
    public string Category { get; private set; } = "Mercado";
    public decimal TotalSpent { get; private set; }
    public int ItemsCount { get; private set; }
    public string ItemsJson { get; private set; } = "[]";
    public DateTimeOffset CompletedAtUtc { get; private set; }

    public bool IsOwnedBy(string? authUserId) =>
        string.IsNullOrWhiteSpace(OwnerAuthUserId)
        || string.Equals(OwnerAuthUserId, authUserId, StringComparison.Ordinal);
}
