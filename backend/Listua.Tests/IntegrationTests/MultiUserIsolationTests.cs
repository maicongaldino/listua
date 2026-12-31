using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using FluentAssertions;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Listua.Tests.IntegrationTests;

public sealed class MultiUserIsolationTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;

    public MultiUserIsolationTests(WebApplicationFactory<Program> factory)
    {
        _factory = factory;
    }

    private HttpClient CreateClientForUser(string authUserId)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Auth-User-Id", authUserId);
        return client;
    }

    [Fact]
    public async Task Lists_ShouldBeIsolatedByUser_AndAllowJoinedParticipantsWithoutDeletePermission()
    {
        var userA = $"user-a-{Guid.NewGuid():N}";
        var userB = $"user-b-{Guid.NewGuid():N}";
        using var clientA = CreateClientForUser(userA);
        using var clientB = CreateClientForUser(userB);

        // 1. Usuário A cria lista
        var createResp = await clientA.PostAsJsonAsync("/api/v1/lists", new
        {
            title = "Mercado do A",
            category = "Mercado",
            ownerName = "Maicon"
        });
        createResp.StatusCode.Should().Be(HttpStatusCode.Created);
        var createdJson = await createResp.Content.ReadFromJsonAsync<JsonElement>();
        var listId = createdJson.GetProperty("id").GetGuid();
        var shareCode = createdJson.GetProperty("shareCode").GetString()!;

        // 2. Usuário B não vê a lista privada de A
        var listsB1 = await clientB.GetFromJsonAsync<JsonElement>("/api/v1/lists");
        listsB1.GetProperty("lists").EnumerateArray()
            .Any(x => x.GetProperty("id").GetGuid() == listId)
            .Should().BeFalse();

        // 3. Usuário B entra na lista por convite
        var joinResp = await clientB.PostAsJsonAsync($"/api/v1/lists/invite/{shareCode}/join", new
        {
            displayName = "Ana"
        });
        joinResp.StatusCode.Should().Be(HttpStatusCode.OK);
        var joinedJson = await joinResp.Content.ReadFromJsonAsync<JsonElement>();
        var participants = joinedJson.GetProperty("participants").EnumerateArray().ToList();
        participants.Should().HaveCount(2);
        participants.Should().Contain(p => p.GetProperty("displayName").GetString() == "Maicon" && p.GetProperty("role").GetString() == "owner");
        participants.Should().Contain(p => p.GetProperty("displayName").GetString() == "Ana" && p.GetProperty("role").GetString() == "participant");

        // 4. Agora Usuário B vê a lista compartilhada
        var listsB2 = await clientB.GetFromJsonAsync<JsonElement>("/api/v1/lists");
        listsB2.GetProperty("lists").EnumerateArray()
            .Any(x => x.GetProperty("id").GetGuid() == listId)
            .Should().BeTrue();

        // 5. Usuário B NÃO pode excluir a lista do dono A (403 Forbidden)
        var forbiddenDelete = await clientB.DeleteAsync($"/api/v1/lists/{listId}");
        forbiddenDelete.StatusCode.Should().Be(HttpStatusCode.Forbidden);

        // 6. Usuário A (dono) adiciona item com autoria registrada
        var addItemResp = await clientA.PostAsJsonAsync($"/api/v1/lists/{listId}/items", new
        {
            name = "Azeite extravirgem",
            quantity = 1,
            unit = "un",
            addedBy = "Maicon"
        });
        addItemResp.StatusCode.Should().Be(HttpStatusCode.Created);

        // 7. Usuário A (dono) consegue excluir a própria lista
        var ownerDelete = await clientA.DeleteAsync($"/api/v1/lists/{listId}");
        ownerDelete.StatusCode.Should().Be(HttpStatusCode.NoContent);
    }

    [Fact]
    public async Task Security_ShouldBlockIdorAcrossUsers_AllowGuestWithShareCode_AndWipeAllDataOnLgpdDelete()
    {
        var userA = $"sec-a-{Guid.NewGuid():N}";
        var userB = $"sec-b-{Guid.NewGuid():N}";
        using var clientA = CreateClientForUser(userA);
        using var clientB = CreateClientForUser(userB);
        using var guestClient = _factory.CreateClient();

        // 1. Usuário A cria perfil + lista + item
        (await clientA.PutAsJsonAsync("/api/v1/users/me", new { displayName = "Maicon", authProvider = "google" }))
            .StatusCode.Should().Be(HttpStatusCode.OK);

        var createResp = await clientA.PostAsJsonAsync("/api/v1/lists", new
        {
            title = "Lista Privada A",
            category = "Mercado",
            ownerName = "Maicon"
        });
        var created = await createResp.Content.ReadFromJsonAsync<JsonElement>();
        var listId = created.GetProperty("id").GetGuid();
        var shareCode = created.GetProperty("shareCode").GetString()!;

        var addResp = await clientA.PostAsJsonAsync($"/api/v1/lists/{listId}/items", new
        {
            name = "Arroz",
            quantity = 1,
            unit = "kg"
        });
        var itemId = (await addResp.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("itemId").GetGuid();

        // 2. Usuário B (não participante) é bloqueado (403) em todas as mutações na lista de A
        (await clientB.PostAsJsonAsync($"/api/v1/lists/{listId}/items", new { name = "Intruso", quantity = 1, unit = "un" }))
            .StatusCode.Should().Be(HttpStatusCode.Forbidden);
        (await clientB.PatchAsJsonAsync($"/api/v1/lists/{listId}/items/{itemId}/toggle", new { actorName = "B" }))
            .StatusCode.Should().Be(HttpStatusCode.Forbidden);
        (await clientB.PutAsJsonAsync($"/api/v1/lists/{listId}/items/{itemId}", new { name = "Hack", quantity = 1, unit = "un" }))
            .StatusCode.Should().Be(HttpStatusCode.Forbidden);
        (await clientB.DeleteAsync($"/api/v1/lists/{listId}/items/{itemId}"))
            .StatusCode.Should().Be(HttpStatusCode.Forbidden);
        (await clientB.PostAsync($"/api/v1/lists/{listId}/complete", null))
            .StatusCode.Should().Be(HttpStatusCode.Forbidden);
        (await clientB.PostAsJsonAsync($"/api/v1/lists/{listId}/duplicate", new { newTitle = "Roubada" }))
            .StatusCode.Should().Be(HttpStatusCode.Forbidden);

        // 3. Convidado SEM X-Share-Code é bloqueado (403), mas COM X-Share-Code válido consegue marcar e adicionar
        (await guestClient.PatchAsJsonAsync($"/api/v1/lists/{listId}/items/{itemId}/toggle", new { actorName = "SemCodigo" }))
            .StatusCode.Should().Be(HttpStatusCode.Forbidden);

        guestClient.DefaultRequestHeaders.Add("X-Share-Code", shareCode);
        (await guestClient.PatchAsJsonAsync($"/api/v1/lists/{listId}/items/{itemId}/toggle", new { actorName = "Convidado" }))
            .StatusCode.Should().Be(HttpStatusCode.OK);
        (await guestClient.PostAsJsonAsync($"/api/v1/lists/{listId}/items", new { name = "Feijão", quantity = 1, unit = "kg", addedBy = "Convidado" }))
            .StatusCode.Should().Be(HttpStatusCode.Created);

        // 4. Usuário A finaliza compra (gera histórico) e depois exclui conta LGPD -> listas e histórico somem
        (await clientA.PostAsync($"/api/v1/lists/{listId}/complete", null))
            .StatusCode.Should().Be(HttpStatusCode.Created);
        (await clientA.DeleteAsync("/api/v1/users/me"))
            .StatusCode.Should().Be(HttpStatusCode.NoContent);

        var listsAfter = await clientA.GetFromJsonAsync<JsonElement>("/api/v1/lists");
        listsAfter.GetProperty("lists").EnumerateArray().Should().BeEmpty();

        var historyAfter = await clientA.GetFromJsonAsync<JsonElement>("/api/v1/history");
        historyAfter.GetProperty("entries").EnumerateArray().Should().BeEmpty();
    }
}
