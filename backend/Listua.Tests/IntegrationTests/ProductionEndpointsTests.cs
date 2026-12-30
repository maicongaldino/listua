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

        // 3. Edita o item adicionado (PUT)
        var updateRes = await client.PutAsJsonAsync($"/api/v1/lists/{listId}/items/{itemId}", new
        {
            Name = "Carvão ecológico 5kg",
            Quantity = 2m,
            Unit = "sc",
            Notes = "Saco grande",
            EstimatedPrice = 32m,
            PhotoUrl = (string?)null
        });
        updateRes.StatusCode.Should().Be(HttpStatusCode.OK);
        (await updateRes.Content.ReadAsStringAsync()).Should().Contain("5kg");

        // 4. Convidado consulta lista pelo código do WhatsApp
        var inviteRes = await client.GetAsync($"/api/v1/lists/invite/{shareCode}");
        inviteRes.StatusCode.Should().Be(HttpStatusCode.OK);
        var inviteBody = await inviteRes.Content.ReadAsStringAsync();
        inviteBody.Should().Contain("Churrasco Fam");
        inviteBody.Should().Contain("5kg");

        // 5. Remove item
        var deleteRes = await client.DeleteAsync($"/api/v1/lists/{listId}/items/{itemId}");
        deleteRes.StatusCode.Should().Be(HttpStatusCode.NoContent);

        // 6. Confirma remoção na consulta por convite
        var afterDeleteRes = await client.GetAsync($"/api/v1/lists/invite/{shareCode}");
        afterDeleteRes.StatusCode.Should().Be(HttpStatusCode.OK);
        (await afterDeleteRes.Content.ReadAsStringAsync()).Should().NotContain("5kg");

        // 7. Exclui a lista inteira
        var deleteListRes = await client.DeleteAsync($"/api/v1/lists/{listId}");
        deleteListRes.StatusCode.Should().Be(HttpStatusCode.NoContent);

        var inviteAfterListDelete = await client.GetAsync($"/api/v1/lists/invite/{shareCode}");
        inviteAfterListDelete.StatusCode.Should().Be(HttpStatusCode.NotFound);

        // 8. Confirma versão SemVer no /health
        var healthRes = await client.GetAsync("/health");
        healthRes.StatusCode.Should().Be(HttpStatusCode.OK);
        (await healthRes.Content.ReadAsStringAsync()).Should().MatchRegex("\"version\":\"\\d+\\.\\d+\\.\\d+\"");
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
