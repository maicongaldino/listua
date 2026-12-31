using Listua.Domain.Entities;
using Listua.Domain.Interfaces;
using Listua.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Listua.Infrastructure.Repositories;

public sealed class ShoppingListRepository(ListuaDbContext context) : IShoppingListRepository
{
    public async Task<IReadOnlyList<ShoppingList>> GetAllAsync(CancellationToken cancellationToken = default) =>
        await context.ShoppingLists
            .Include(x => x.Items)
            .Include(x => x.Participants)
            .OrderByDescending(x => x.UpdatedAtUtc)
            .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<ShoppingList>> GetAllForUserAsync(
        string? authUserId,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(authUserId))
            return await GetAllAsync(cancellationToken);

        return await context.ShoppingLists
            .Include(x => x.Items)
            .Include(x => x.Participants)
            .Where(x => x.OwnerAuthUserId == authUserId
                || x.Participants.Any(p => p.AuthUserId == authUserId))
            .OrderByDescending(x => x.UpdatedAtUtc)
            .ToListAsync(cancellationToken);
    }

    public async Task<ShoppingList?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default) =>
        await context.ShoppingLists
            .Include(x => x.Items)
            .Include(x => x.Participants)
            .FirstOrDefaultAsync(x => x.Id == id, cancellationToken);

    public async Task<ShoppingList?> GetByShareCodeAsync(string shareCode, CancellationToken cancellationToken = default) =>
        await context.ShoppingLists
            .Include(x => x.Items)
            .Include(x => x.Participants)
            .FirstOrDefaultAsync(x => x.ShareCodeValue == shareCode, cancellationToken);

    public async Task AddAsync(ShoppingList list, CancellationToken cancellationToken = default)
    {
        await context.ShoppingLists.AddAsync(list, cancellationToken);
        await context.SaveChangesAsync(cancellationToken);
    }

    public async Task UpdateAsync(ShoppingList list, CancellationToken cancellationToken = default)
    {
        await context.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAsync(ShoppingList list, CancellationToken cancellationToken = default)
    {
        context.ShoppingLists.Remove(list);
        await context.SaveChangesAsync(cancellationToken);
    }
}
