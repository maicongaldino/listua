using Listua.Domain.Entities;

namespace Listua.Domain.Interfaces;

public interface IShoppingListRepository
{
    Task<IReadOnlyList<ShoppingList>> GetAllAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ShoppingList>> GetAllForUserAsync(string? authUserId, CancellationToken cancellationToken = default);
    Task<ShoppingList?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);
    Task<ShoppingList?> GetByShareCodeAsync(string shareCode, CancellationToken cancellationToken = default);
    Task AddAsync(ShoppingList list, CancellationToken cancellationToken = default);
    Task UpdateAsync(ShoppingList list, CancellationToken cancellationToken = default);
    Task DeleteAsync(ShoppingList list, CancellationToken cancellationToken = default);
    Task DeleteAllOwnedByUserAndRemoveParticipationsAsync(string authUserId, CancellationToken cancellationToken = default);
}
