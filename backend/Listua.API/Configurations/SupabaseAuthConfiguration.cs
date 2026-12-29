using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;

namespace Listua.API.Configurations;

public static class SupabaseAuthConfiguration
{
    public static WebApplicationBuilder AddListuaSupabaseAuth(this WebApplicationBuilder builder)
    {
        var jwtSecret = builder.Configuration["Supabase:JwtSecret"];
        var issuer = builder.Configuration["Supabase:Issuer"];
        var audience = builder.Configuration["Supabase:Audience"] ?? "authenticated";
        var jwtConfigured = !string.IsNullOrWhiteSpace(jwtSecret);

        if (jwtConfigured)
        {
            builder.Services
                .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
                .AddJwtBearer(options =>
                {
                    options.MapInboundClaims = false;
                    options.TokenValidationParameters = new TokenValidationParameters
                    {
                        ValidateIssuerSigningKey = true,
                        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecret!)),
                        ValidateIssuer = !string.IsNullOrWhiteSpace(issuer),
                        ValidIssuer = issuer,
                        ValidateAudience = !string.IsNullOrWhiteSpace(audience),
                        ValidAudience = audience,
                        ValidateLifetime = true,
                        ClockSkew = TimeSpan.FromMinutes(1)
                    };
                });
        }
        else
        {
            builder.Services.AddAuthentication();
        }

        builder.Services.AddAuthorization();
        return builder;
    }

    public static bool IsJwtConfigured(IConfiguration configuration) =>
        !string.IsNullOrWhiteSpace(configuration["Supabase:JwtSecret"]);

    public static string? ResolveAuthUserId(HttpContext http, IConfiguration configuration)
    {
        if (http.User.Identity?.IsAuthenticated == true)
        {
            return http.User.FindFirst("sub")?.Value
                ?? http.User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        }

        var jwtConfigured = IsJwtConfigured(configuration);
        if (jwtConfigured && http.Request.Headers.ContainsKey("Authorization"))
        {
            return null;
        }

        var allowDevFallback = configuration.GetValue<bool?>("Supabase:AllowDevHeaderFallback") ?? !jwtConfigured;
        return allowDevFallback
            ? http.Request.Headers["X-Auth-User-Id"].FirstOrDefault()
            : null;
    }
}
