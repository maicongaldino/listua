using System.Net;
using System.Net.Http.Json;
using FluentAssertions;
using Listua.Application.Users.UseCases.GetProfile;
using Listua.Application.Users.UseCases.UpsertProfile;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Listua.Tests.IntegrationTests;

public sealed class UserProfileApiTests(WebApplicationFactory<Program> factory)
    : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task UpsertAndGetProfile_ShouldPersistMinimalProfileAndPreferences()
    {
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Auth-User-Id", "supa-user-001");

        var putResp = await client.PutAsJsonAsync("/api/v1/users/me", new
        {
            displayName = "Maicon",
            email = "maicon@example.com",
            authProvider = "email_otp",
            avatarUrl = "https://cdn.listua.app/avatars/maicon.png",
            themePreference = "light",
            reducedMotion = true,
            notificationsEnabled = true,
            acceptedTermsVersion = "1.0"
        });

        putResp.StatusCode.Should().Be(HttpStatusCode.OK);
        var saved = await putResp.Content.ReadFromJsonAsync<UpsertUserProfileResponse>();
        saved!.DisplayName.Should().Be("Maicon");
        saved.ThemePreference.Should().Be("light");
        saved.ReducedMotion.Should().BeTrue();

        var getResp = await client.GetAsync("/api/v1/users/me");
        getResp.StatusCode.Should().Be(HttpStatusCode.OK);
        var loaded = await getResp.Content.ReadFromJsonAsync<GetUserProfileResponse>();
        loaded!.Found.Should().BeTrue();
        loaded.DisplayName.Should().Be("Maicon");
    }

    [Fact]
    public async Task GetProfile_WithoutAuthHeader_ShouldReturnUnauthorized()
    {
        var client = factory.CreateClient();
        var response = await client.GetAsync("/api/v1/users/me");
        response.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }
}
