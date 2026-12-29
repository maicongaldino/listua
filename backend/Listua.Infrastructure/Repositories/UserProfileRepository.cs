using Listua.Domain.Entities;
using Listua.Domain.Interfaces;
using Listua.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Listua.Infrastructure.Repositories;

public sealed class UserProfileRepository(ListuaDbContext context) : IUserProfileRepository
{
    public async Task<UserProfile?> GetByAuthUserIdAsync(string authUserId, CancellationToken cancellationToken = default) =>
        await context.UserProfiles.FirstOrDefaultAsync(x => x.AuthUserId == authUserId, cancellationToken);

    public async Task AddAsync(UserProfile profile, CancellationToken cancellationToken = default)
    {
        await context.UserProfiles.AddAsync(profile, cancellationToken);
        await context.SaveChangesAsync(cancellationToken);
    }

    public async Task UpdateAsync(UserProfile profile, CancellationToken cancellationToken = default)
    {
        await context.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAsync(UserProfile profile, CancellationToken cancellationToken = default)
    {
        context.UserProfiles.Remove(profile);
        await context.SaveChangesAsync(cancellationToken);
    }
}
