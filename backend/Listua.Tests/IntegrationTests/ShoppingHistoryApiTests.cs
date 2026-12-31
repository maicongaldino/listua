using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using FluentAssertions;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Listua.Tests.IntegrationTests;

public sealed class ShoppingHistoryApiTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;

    public ShoppingHistoryApiTests(WebApplicationFactory<Program> factory)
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
    public async Task CompleteList_ShouldPersistHistory_ResetItems_IsolateByUser_AndDuplicateToNewList()
    {
        var userA = $"hist-a-{Guid.NewGuid():N}";
        var userB = $"hist-b-{Guid.NewGuid():N}";
        using var clientA = CreateClientForUser(userA);
        using var clientB = CreateClientForUser(userB);

        // 1. Usuário A cria lista e adiciona 2 itens com preço
        var createResp = await clientA.PostAsJsonAsync("/api/v1/lists", new
        {
            title = "Feira de Sábado",
            category = "Mercado",
            ownerName = "Maicon"
        });
        createResp.StatusCode.Should().Be(HttpStatusCode.Created);
        var listId = (await createResp.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetGuid();

        var item1Resp = await clientA.PostAsJsonAsync($"/api/v1/lists/{listId}/items", new
        {
            name = "Café torrado",
            quantity = 2,
            unit = "pct",
            estimatedPrice = 18.50
        });
        var item1Id = (await item1Resp.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("itemId").GetGuid();

        var item2Resp = await clientA.PostAsJsonAsync($"/api/v1/lists/{listId}/items", new
        {
            name = "Leite integral",
            quantity = 3,
            unit = "L",
            estimatedPrice = 5.00
        });
        var item2Id = (await item2Resp.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("itemId").GetGuid();

        // Marca ambos os itens como comprados
        (await clientA.PatchAsJsonAsync($"/api/v1/lists/{listId}/items/{item1Id}/toggle", new { actorName = "Maicon" }))
            .StatusCode.Should().Be(HttpStatusCode.OK);
        (await clientA.PatchAsJsonAsync($"/api/v1/lists/{listId}/items/{item2Id}/toggle", new { actorName = "Maicon" }))
            .StatusCode.Should().Be(HttpStatusCode.OK);

        // 2. Finaliza compra -> persiste histórico e reseta itens da lista
        var completeResp = await clientA.PostAsync($"/api/v1/lists/{listId}/complete", content: null);
        completeResp.StatusCode.Should().Be(HttpStatusCode.Created);
        var completedEntry = await completeResp.Content.ReadFromJsonAsync<JsonElement>();
        var historyId = completedEntry.GetProperty("id").GetGuid();
        completedEntry.GetProperty("title").GetString().Should().Be("Feira de Sábado");
        completedEntry.GetProperty("itemsCount").GetInt32().Should().Be(2);
        completedEntry.GetProperty("totalSpent").GetDecimal().Should().Be(52.00m);
        completedEntry.GetProperty("items").GetArrayLength().Should().Be(2);

        // Verifica que os itens da lista original foram resetados para não comprados
        var listsA = await clientA.GetFromJsonAsync<JsonElement>("/api/v1/lists");
        var originalList = listsA.GetProperty("lists").EnumerateArray()
            .Single(l => l.GetProperty("id").GetGuid() == listId);
        originalList.GetProperty("purchasedItems").GetInt32().Should().Be(0);

        // 3. GET /api/v1/history retorna o registro para A, mas não para B (isolamento)
        var historyA = await clientA.GetFromJsonAsync<JsonElement>("/api/v1/history");
        historyA.GetProperty("entries").EnumerateArray()
            .Any(e => e.GetProperty("id").GetGuid() == historyId)
            .Should().BeTrue();

        var historyB = await clientB.GetFromJsonAsync<JsonElement>("/api/v1/history");
        historyB.GetProperty("entries").EnumerateArray()
            .Any(e => e.GetProperty("id").GetGuid() == historyId)
            .Should().BeFalse();

        // 4. Usuário B não consegue duplicar histórico de A (404)
        var forbiddenDup = await clientB.PostAsJsonAsync($"/api/v1/history/{historyId}/duplicate", new { ownerName = "Ana" });
        forbiddenDup.StatusCode.Should().Be(HttpStatusCode.NotFound);

        // 5. Usuário A duplica do histórico -> cria nova lista real com todos os itens desmarcados
        var dupResp = await clientA.PostAsJsonAsync($"/api/v1/history/{historyId}/duplicate", new { ownerName = "Maicon" });
        dupResp.StatusCode.Should().Be(HttpStatusCode.Created);
        var dupList = await dupResp.Content.ReadFromJsonAsync<JsonElement>();
        var dupListId = dupList.GetProperty("id").GetGuid();
        dupListId.Should().NotBe(listId);
        dupList.GetProperty("title").GetString().Should().Be("Feira de Sábado (Nova)");
        dupList.GetProperty("totalItems").GetInt32().Should().Be(2);
        dupList.GetProperty("purchasedItems").GetInt32().Should().Be(0);
    }
}
