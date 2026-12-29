using Listua.Domain.Entities;

namespace Listua.Domain.Interfaces;

public interface IUserProfileRepository
{
    Task<UserProfile?> GetByAuthUserIdAsync(string authUserId, CancellationToken cancellationToken = default);
    Task AddAsync(UserProfile profile, CancellationToken cancellationToken = default);
    Task UpdateAsync(UserProfile profile, CancellationToken cancellationToken = default);
    Task DeleteAsync(UserProfile profile, CancellationToken cancellationToken = default);
}
