using Listua.Domain.Interfaces;
using Listua.Infrastructure.Data;
using Listua.Infrastructure.Repositories;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Listua.Infrastructure.Configurations;

public static class DependencyInjection
{
    public static IServiceCollection AddListuaInfrastructure(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("DefaultConnection");

        if (!string.IsNullOrWhiteSpace(connectionString))
        {
            services.AddDbContext<ListuaDbContext>(options =>
                options.UseNpgsql(connectionString));
        }
        else
        {
            services.AddDbContext<ListuaDbContext>(options =>
                options.UseInMemoryDatabase("ListuaLocalDb"));
        }

        services.AddScoped<IShoppingListRepository, ShoppingListRepository>();
        services.AddScoped<IShoppingHistoryRepository, ShoppingHistoryRepository>();
        services.AddScoped<IUserProfileRepository, UserProfileRepository>();
        return services;
    }
}
