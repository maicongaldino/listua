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

    public async Task DeleteAllOwnedByUserAndRemoveParticipationsAsync(
        string authUserId,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(authUserId)) return;

        var ownedLists = await context.ShoppingLists
            .Where(l => l.OwnerAuthUserId == authUserId)
            .ToListAsync(cancellationToken);

        if (ownedLists.Count > 0)
            context.ShoppingLists.RemoveRange(ownedLists);

        var participations = await context.ShoppingListParticipants
            .Where(p => p.AuthUserId == authUserId)
            .ToListAsync(cancellationToken);

        if (participations.Count > 0)
            context.ShoppingListParticipants.RemoveRange(participations);

        if (ownedLists.Count > 0 || participations.Count > 0)
            await context.SaveChangesAsync(cancellationToken);
    }
}
