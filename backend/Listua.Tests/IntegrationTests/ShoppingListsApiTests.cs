using System.Net;
using System.Net.Http.Json;
using FluentAssertions;
using Listua.Application.ShoppingLists.UseCases.AddItem;
using Listua.Application.ShoppingLists.UseCases.Create;
using Listua.Application.ShoppingLists.UseCases.ToggleItem;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Listua.Tests.IntegrationTests;

public sealed class ShoppingListsApiTests(WebApplicationFactory<Program> factory)
    : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task FullListLifecycle_CreateAddToggle_ShouldSucceed()
    {
        var client = factory.CreateClient();

        var health = await client.GetAsync("/health");
        health.StatusCode.Should().Be(HttpStatusCode.OK);

        var createResp = await client.PostAsJsonAsync("/api/v1/lists", new
        {
            title = "Feira de Sábado",
            category = "Hortifruti",
            budgetAmount = 180.00m,
            ownerName = "Maicon"
        });
        createResp.StatusCode.Should().Be(HttpStatusCode.Created);
        var created = await createResp.Content.ReadFromJsonAsync<CreateShoppingListResponse>();
        created.Should().NotBeNull();

        var addResp = await client.PostAsJsonAsync($"/api/v1/lists/{created!.Id}/items", new
        {
            name = "Abacate Hass",
            quantity = 2,
            unit = "un",
            notes = "Bem maduro",
            estimatedPrice = 7.50m
        });
        addResp.StatusCode.Should().Be(HttpStatusCode.Created);
        var added = await addResp.Content.ReadFromJsonAsync<AddShoppingItemResponse>();
        added!.ItemId.Should().NotBeNull();

        var toggleResp = await client.PatchAsJsonAsync(
            $"/api/v1/lists/{created.Id}/items/{added.ItemId}/toggle",
            new { actorName = "Ana" });
        toggleResp.StatusCode.Should().Be(HttpStatusCode.OK);
        var toggled = await toggleResp.Content.ReadFromJsonAsync<ToggleShoppingItemResponse>();
        toggled!.IsPurchased.Should().BeTrue();
        toggled.ListCompleted.Should().BeTrue();
        toggled.CompletionRatio.Should().Be(1.0);
    }

    [Fact]
    public async Task CreateList_WithEmptyTitle_ShouldReturnValidationProblem()
    {
        var client = factory.CreateClient();
        var response = await client.PostAsJsonAsync("/api/v1/lists", new
        {
            title = "",
            category = "Mercado"
        });

        response.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }
}
