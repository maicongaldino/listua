using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using FluentAssertions;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Listua.Tests.IntegrationTests;

public sealed class ProductionEndpointsTests(WebApplicationFactory<Program> factory)
    : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task InviteLookup_And_RemoveItem_ShouldWorkEndToEnd()
    {
        var client = factory.CreateClient();

        // 1. Cria lista
        var createRes = await client.PostAsJsonAsync("/api/v1/lists", new
        {
            Title = "Churrasco Família",
            Category = "Evento",
            BudgetAmount = 320m,
            OwnerName = "Maicon"
        });
        createRes.StatusCode.Should().Be(HttpStatusCode.Created);
        using var createDoc = JsonDocument.Parse(await createRes.Content.ReadAsStringAsync());
        var listId = createDoc.RootElement.GetProperty("id").GetGuid();
        var shareCode = createDoc.RootElement.GetProperty("shareCode").GetString()!;

        // 2. Adiciona item
        var addRes = await client.PostAsJsonAsync($"/api/v1/lists/{listId}/items", new
        {
            Name = "Carvão vegetal",
            Quantity = 1m,
            Unit = "sc",
            EstimatedPrice = 28m
        });
        addRes.StatusCode.Should().Be(HttpStatusCode.Created);
        using var addDoc = JsonDocument.Parse(await addRes.Content.ReadAsStringAsync());
        var itemId = addDoc.RootElement.GetProperty("itemId").GetGuid();

        // 3. Convidado consulta lista pelo código do WhatsApp
        var inviteRes = await client.GetAsync($"/api/v1/lists/invite/{shareCode}");
        inviteRes.StatusCode.Should().Be(HttpStatusCode.OK);
        var inviteBody = await inviteRes.Content.ReadAsStringAsync();
        inviteBody.Should().Contain("Churrasco Fam");
        inviteBody.Should().Contain("Carv");

        // 4. Remove item
        var deleteRes = await client.DeleteAsync($"/api/v1/lists/{listId}/items/{itemId}");
        deleteRes.StatusCode.Should().Be(HttpStatusCode.NoContent);

        // 5. Confirma remoção na consulta por convite
        var afterDeleteRes = await client.GetAsync($"/api/v1/lists/invite/{shareCode}");
        afterDeleteRes.StatusCode.Should().Be(HttpStatusCode.OK);
        (await afterDeleteRes.Content.ReadAsStringAsync()).Should().NotContain("Carv");
    }

    [Fact]
    public async Task DeleteProfile_Lgpd_ShouldRemoveUserPermanently()
    {
        var client = factory.CreateClient();
        var userId = $"lgpd-user-{Guid.NewGuid():N}";
        client.DefaultRequestHeaders.Add("X-Auth-User-Id", userId);

        var putRes = await client.PutAsJsonAsync("/api/v1/users/me", new
        {
            DisplayName = "Ana",
            Email = "ana@listua.app",
            AuthProvider = "email_otp",
            AcceptedTermsVersion = "1.0"
        });
        putRes.StatusCode.Should().Be(HttpStatusCode.OK);

        var deleteRes = await client.DeleteAsync("/api/v1/users/me");
        deleteRes.StatusCode.Should().Be(HttpStatusCode.NoContent);

        var getAfterDelete = await client.GetAsync("/api/v1/users/me");
        getAfterDelete.StatusCode.Should().Be(HttpStatusCode.NotFound);
    }
}
