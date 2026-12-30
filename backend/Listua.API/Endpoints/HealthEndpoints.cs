using System.Reflection;
using Listua.API.Configurations;

namespace Listua.API.Endpoints;

public static class HealthEndpoints
{
    public static IEndpointRouteBuilder MapHealthEndpoints(this IEndpointRouteBuilder app, IConfiguration configuration)
    {
        var hasPostgres = !string.IsNullOrWhiteSpace(configuration.GetConnectionString("DefaultConnection"));
        var jwtConfigured = SupabaseAuthConfiguration.IsJwtConfigured(configuration);
        var version = typeof(HealthEndpoints).Assembly
            .GetCustomAttribute<AssemblyInformationalVersionAttribute>()?
            .InformationalVersion?
            .Split('+')[0] ?? "1.0.0";

        app.MapGet("/health", () => Results.Ok(new
        {
            service = "Listua.API",
            version,
            status = "healthy",
            database = hasPostgres ? "postgresql" : "inmemory",
            auth = jwtConfigured ? "supabase-jwt" : "dev-header"
        }))
            .WithName("HealthCheck")
            .WithTags("Sistema");

        return app;
    }
}
