using Listua.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Listua.Infrastructure.Data;

public sealed class ListuaDbContext(DbContextOptions<ListuaDbContext> options) : DbContext(options)
{
    public DbSet<ShoppingList> ShoppingLists => Set<ShoppingList>();
    public DbSet<ShoppingItem> ShoppingItems => Set<ShoppingItem>();
    public DbSet<ShoppingListParticipant> ShoppingListParticipants => Set<ShoppingListParticipant>();
    public DbSet<ShoppingHistoryEntry> ShoppingHistory => Set<ShoppingHistoryEntry>();
    public DbSet<UserProfile> UserProfiles => Set<UserProfile>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(ListuaDbContext).Assembly);
    }
}
