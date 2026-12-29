using FluentAssertions;
using Listua.Application.ShoppingLists.UseCases.Create;
using Listua.Application.ShoppingLists.UseCases.ToggleItem;
using Listua.Domain.Entities;
using Listua.Domain.Interfaces;
using Listua.Domain.Services;
using Listua.Tests.TestHelpers;
using Moq;

namespace Listua.Tests.UnitTests;

public sealed class ShoppingListTests
{
    [Fact]
    public async Task CreateHandler_ShouldPersistListAndReturnShareCode()
    {
        var repoMock = new Mock<IShoppingListRepository>();
        var handler = new CreateShoppingListHandler(repoMock.Object);

        var response = await handler.HandleAsync(
            new CreateShoppingListCommand("Churrasco de Domingo", "Evento", 320m, "Maicon"));

        response.Title.Should().Be("Churrasco de Domingo");
        response.ShareCode.Should().StartWith("LST-");
        repoMock.Verify(r => r.AddAsync(It.IsAny<ShoppingList>(), It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task ToggleHandler_ShouldMarkItemPurchasedAndRecalculateProgress()
    {
        var list = ShoppingListBuilder.CreateWithItems();
        var firstItem = list.Items.First();

        var repoMock = new Mock<IShoppingListRepository>();
        repoMock.Setup(r => r.GetByIdAsync(list.Id, It.IsAny<CancellationToken>())).ReturnsAsync(list);

        var handler = new ToggleShoppingItemHandler(repoMock.Object, new ShoppingProgressService());
        var response = await handler.HandleAsync(new ToggleShoppingItemCommand(list.Id, firstItem.Id, "Ana"));

        response.Found.Should().BeTrue();
        response.IsPurchased.Should().BeTrue();
        response.CompletionRatio.Should().Be(0.5);
        response.ListCompleted.Should().BeFalse();
    }

    [Fact]
    public void Duplicate_ShouldCopyItemsResettingPurchasedState()
    {
        var original = ShoppingListBuilder.CreateWithItems();
        original.ToggleItem(original.Items.First().Id, "Maicon");

        var copy = original.Duplicate("Compras Repetidas");

        copy.Title.Should().Be("Compras Repetidas");
        copy.Items.Should().HaveCount(original.Items.Count);
        copy.Items.Should().OnlyContain(i => !i.IsPurchased);
    }
}
