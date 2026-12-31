using Listua.Domain.Entities;
using Listua.Domain.Interfaces;
using Listua.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Listua.Infrastructure.Repositories;

public sealed class ShoppingHistoryRepository(ListuaDbContext context) : IShoppingHistoryRepository
{
    public async Task<IReadOnlyList<ShoppingHistoryEntry>> GetAllForUserAsync(
        string? authUserId,
        CancellationToken cancellationToken = default)
    {
        var query = context.ShoppingHistory.AsQueryable();

        if (!string.IsNullOrWhiteSpace(authUserId))
            query = query.Where(x => x.OwnerAuthUserId == authUserId);

        return await query
            .OrderByDescending(x => x.CompletedAtUtc)
            .ToListAsync(cancellationToken);
    }

    public async Task<ShoppingHistoryEntry?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default) =>
        await context.ShoppingHistory.FirstOrDefaultAsync(x => x.Id == id, cancellationToken);

    public async Task AddAsync(ShoppingHistoryEntry entry, CancellationToken cancellationToken = default)
    {
        await context.ShoppingHistory.AddAsync(entry, cancellationToken);
        await context.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAllForUserAsync(string authUserId, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(authUserId)) return;

        var entries = await context.ShoppingHistory
            .Where(h => h.OwnerAuthUserId == authUserId)
            .ToListAsync(cancellationToken);

        if (entries.Count > 0)
        {
            context.ShoppingHistory.RemoveRange(entries);
            await context.SaveChangesAsync(cancellationToken);
        }
    }
}
