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
            .OrderByDescending(x => x.UpdatedAtUtc)
            .ToListAsync(cancellationToken);

    public async Task<ShoppingList?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default) =>
        await context.ShoppingLists
            .Include(x => x.Items)
            .FirstOrDefaultAsync(x => x.Id == id, cancellationToken);

    public async Task<ShoppingList?> GetByShareCodeAsync(string shareCode, CancellationToken cancellationToken = default) =>
        await context.ShoppingLists
            .Include(x => x.Items)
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
