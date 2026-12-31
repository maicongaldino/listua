using Listua.Domain.Entities;

namespace Listua.Domain.Interfaces;

public interface IShoppingHistoryRepository
{
    Task<IReadOnlyList<ShoppingHistoryEntry>> GetAllForUserAsync(
        string? authUserId,
        CancellationToken cancellationToken = default);

    Task<ShoppingHistoryEntry?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task AddAsync(ShoppingHistoryEntry entry, CancellationToken cancellationToken = default);

    Task DeleteAllForUserAsync(string authUserId, CancellationToken cancellationToken = default);
}
