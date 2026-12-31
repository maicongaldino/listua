namespace Listua.Domain.Entities;

public sealed class ShoppingListParticipant
{
    private ShoppingListParticipant() { }

    public ShoppingListParticipant(
        Guid shoppingListId,
        string displayName,
        string? authUserId = null,
        string role = "participant")
    {
        if (string.IsNullOrWhiteSpace(displayName))
            throw new ArgumentException("O apelido do participante é obrigatório.", nameof(displayName));

        Id = Guid.NewGuid();
        ShoppingListId = shoppingListId;
        AuthUserId = string.IsNullOrWhiteSpace(authUserId) ? null : authUserId.Trim();
        DisplayName = displayName.Trim();
        Role = string.IsNullOrWhiteSpace(role) ? "participant" : role.Trim().ToLowerInvariant();
        JoinedAtUtc = DateTimeOffset.UtcNow;
    }

    public Guid Id { get; private set; }
    public Guid ShoppingListId { get; private set; }
    public string? AuthUserId { get; private set; }
    public string DisplayName { get; private set; } = string.Empty;
    public string Role { get; private set; } = "participant";
    public DateTimeOffset JoinedAtUtc { get; private set; }

    public void UpdateDisplayName(string displayName)
    {
        if (!string.IsNullOrWhiteSpace(displayName))
        {
            DisplayName = displayName.Trim();
        }
    }
}
