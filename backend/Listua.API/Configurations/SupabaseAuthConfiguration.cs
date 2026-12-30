using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace Listua.API.Configurations;

public static class SupabaseAuthConfiguration
{
    public static WebApplicationBuilder AddListuaSupabaseAuth(this WebApplicationBuilder builder)
    {
        var jwtSecret = builder.Configuration["Supabase:JwtSecret"];
        var issuer = builder.Configuration["Supabase:Issuer"];
        var audience = builder.Configuration["Supabase:Audience"] ?? "authenticated";
        var jwtConfigured = IsJwtConfigured(builder.Configuration);

        if (jwtConfigured)
        {
            SymmetricSecurityKey? symmetricKey = !string.IsNullOrWhiteSpace(jwtSecret)
                ? new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecret))
                : null;
            SupabaseJwksCache? jwksCache =
                !string.IsNullOrWhiteSpace(issuer) && Uri.TryCreate(issuer, UriKind.Absolute, out _)
                    ? new SupabaseJwksCache(issuer)
                    : null;

            builder.Services
                .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
                .AddJwtBearer(options =>
                {
                    options.MapInboundClaims = false;
                    options.TokenValidationParameters = new TokenValidationParameters
                    {
                        ValidateIssuerSigningKey = true,
                        IssuerSigningKey = symmetricKey,
                        IssuerSigningKeyResolver = (_, securityToken, kid, _) =>
                        {
                            var alg = securityToken switch
                            {
                                JsonWebToken jsonWebToken => jsonWebToken.Alg,
                                JwtSecurityToken jwtSecurityToken => jwtSecurityToken.Header.Alg,
                                _ => null
                            };

                            if (symmetricKey is not null
                                && !string.IsNullOrWhiteSpace(alg)
                                && alg.StartsWith("HS", StringComparison.OrdinalIgnoreCase))
                            {
                                return [symmetricKey];
                            }

                            if (jwksCache is not null)
                            {
                                var jwksKeys = jwksCache.GetSigningKeys(kid).ToList();
                                if (jwksKeys.Count > 0)
                                {
                                    return jwksKeys;
                                }
                            }

                            return symmetricKey is not null ? [symmetricKey] : [];
                        },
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
        !string.IsNullOrWhiteSpace(configuration["Supabase:JwtSecret"])
        || !string.IsNullOrWhiteSpace(configuration["Supabase:Issuer"]);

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
