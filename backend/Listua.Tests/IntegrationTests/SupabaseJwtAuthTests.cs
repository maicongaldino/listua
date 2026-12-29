using System.IdentityModel.Tokens.Jwt;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Claims;
using System.Text;
using FluentAssertions;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;

namespace Listua.Tests.IntegrationTests;

public sealed class SupabaseJwtAuthTests
{
    private const string TestJwtSecret = "listua-super-secret-supabase-jwt-key-2026-min-32-chars!";
    private const string TestIssuer = "https://listua-test.supabase.co/auth/v1";

    private static WebApplicationFactory<Program> CreateJwtFactory()
    {
        return new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseSetting("Supabase:JwtSecret", TestJwtSecret);
            builder.UseSetting("Supabase:Issuer", TestIssuer);
            builder.UseSetting("Supabase:Audience", "authenticated");
            builder.UseSetting("Supabase:AllowDevHeaderFallback", "false");
        });
    }

    private static string CreateSignedJwt(string sub, string secret = TestJwtSecret)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secret));
        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var token = new JwtSecurityToken(
            issuer: TestIssuer,
            audience: "authenticated",
            claims:
            [
                new Claim("sub", sub),
                new Claim("email", "maicon@listua.app"),
                new Claim("role", "authenticated")
            ],
            expires: DateTime.UtcNow.AddHours(1),
            signingCredentials: creds);

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    [Fact]
    public async Task PutAndGetProfile_WithValidSupabaseJwt_ShouldSucceed()
    {
        await using var factory = CreateJwtFactory();
        var client = factory.CreateClient();

        var jwt = CreateSignedJwt("supa-uid-999");
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", jwt);

        var putResponse = await client.PutAsJsonAsync("/api/v1/users/me", new
        {
            DisplayName = "Maicon",
            Email = "maicon@listua.app",
            AuthProvider = "email_otp",
            ThemePreference = "dark",
            AcceptedTermsVersion = "1.0"
        });

        putResponse.StatusCode.Should().Be(HttpStatusCode.OK);

        var getResponse = await client.GetAsync("/api/v1/users/me");
        getResponse.StatusCode.Should().Be(HttpStatusCode.OK);
        var body = await getResponse.Content.ReadAsStringAsync();
        body.Should().Contain("Maicon");
    }

    [Fact]
    public async Task GetProfile_WithInvalidSignatureJwt_ShouldReturnUnauthorized()
    {
        await using var factory = CreateJwtFactory();
        var client = factory.CreateClient();

        var badJwt = CreateSignedJwt("supa-uid-999", "wrong-secret-key-that-must-fail-validation-123456!");
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", badJwt);

        var response = await client.GetAsync("/api/v1/users/me");
        response.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task GetProfile_WithOnlyDevHeaderWhenFallbackDisabled_ShouldReturnUnauthorized()
    {
        await using var factory = CreateJwtFactory();
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Auth-User-Id", "supa-uid-999");

        var response = await client.GetAsync("/api/v1/users/me");
        response.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task HealthEndpoint_WhenJwtConfigured_ShouldReportSupabaseJwtMode()
    {
        await using var factory = CreateJwtFactory();
        var client = factory.CreateClient();

        var response = await client.GetAsync("/health");
        response.StatusCode.Should().Be(HttpStatusCode.OK);
        var body = await response.Content.ReadAsStringAsync();
        body.Should().Contain("supabase-jwt");
    }
}
