using FluentAssertions;
using Listua.Application.ShoppingLists.UseCases.GetByShareCode;
using Listua.Application.ShoppingLists.UseCases.RemoveItem;
using Listua.Application.ShoppingLists.UseCases.ToggleItem;
using Listua.Application.Users.UseCases.DeleteProfile;
using Listua.Domain.Entities;
using Listua.Domain.Interfaces;
using Listua.Domain.Services;
using Listua.Domain.ValueObjects;
using Moq;

namespace Listua.Tests.UnitTests;

public sealed class UseCaseHandlersMoqTests
{
    [Fact]
    public async Task RemoveShoppingItemHandler_WhenItemExists_ShouldRemoveAndPersist()
    {
        var list = new ShoppingList("Compras da Semana", "Mercado");
        var item = list.AddItem("Leite integral", Quantity.Create(2, "un"));

        var repoMock = new Mock<IShoppingListRepository>();
        repoMock.Setup(r => r.GetByIdAsync(list.Id, It.IsAny<CancellationToken>()))
            .ReturnsAsync(list);

        var handler = new RemoveShoppingItemHandler(repoMock.Object);

        var response = await handler.HandleAsync(new RemoveShoppingItemCommand(list.Id, item.Id));

        response.Found.Should().BeTrue();
        list.Items.Should().BeEmpty();
        repoMock.Verify(r => r.UpdateAsync(list, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task RemoveShoppingItemHandler_WhenListNotFound_ShouldNotCallUpdate()
    {
        var repoMock = new Mock<IShoppingListRepository>();
        repoMock.Setup(r => r.GetByIdAsync(It.IsAny<Guid>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((ShoppingList?)null);

        var handler = new RemoveShoppingItemHandler(repoMock.Object);

        var response = await handler.HandleAsync(new RemoveShoppingItemCommand(Guid.NewGuid(), Guid.NewGuid()));

        response.Found.Should().BeFalse();
        repoMock.Verify(r => r.UpdateAsync(It.IsAny<ShoppingList>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task GetShoppingListByShareCodeHandler_ShouldNormalizeCodeAndCalculateProgress()
    {
        var list = new ShoppingList("Feira", "Mercado", Money.Create(200m), "Maicon");
        var boughtItem = list.AddItem("Banana", Quantity.Create(2, "kg"), estimatedPrice: Money.Create(8m));
        list.AddItem("Abacate", Quantity.Create(1, "un"), estimatedPrice: Money.Create(7m));
        list.ToggleItem(boughtItem.Id, "Ana");

        var repoMock = new Mock<IShoppingListRepository>();
        repoMock.Setup(r => r.GetByShareCodeAsync(list.ShareCodeValue, It.IsAny<CancellationToken>()))
            .ReturnsAsync(list);

        var handler = new GetShoppingListByShareCodeHandler(repoMock.Object, new ShoppingProgressService());

        var response = await handler.HandleAsync(
            new GetShoppingListByShareCodeCommand($"  {list.ShareCodeValue.ToLowerInvariant()}  "));

        response.Found.Should().BeTrue();
        response.List.Should().NotBeNull();
        response.List!.TotalItems.Should().Be(2);
        response.List.PurchasedItems.Should().Be(1);
        response.List.PurchasedTotal.Should().Be(16m);
        repoMock.Verify(r => r.GetByShareCodeAsync(list.ShareCodeValue, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task ToggleShoppingItemHandler_WhenItemExists_ShouldToggleAndPersist()
    {
        var list = new ShoppingList("Mercado", "Mercado");
        var item = list.AddItem("Café", Quantity.Create(1, "pct"));

        var repoMock = new Mock<IShoppingListRepository>();
        repoMock.Setup(r => r.GetByIdAsync(list.Id, It.IsAny<CancellationToken>()))
            .ReturnsAsync(list);

        var handler = new ToggleShoppingItemHandler(repoMock.Object, new ShoppingProgressService());

        var response = await handler.HandleAsync(new ToggleShoppingItemCommand(list.Id, item.Id, "Maicon"));

        response.Found.Should().BeTrue();
        response.IsPurchased.Should().BeTrue();
        item.PurchasedBy.Should().Be("Maicon");
        repoMock.Verify(r => r.UpdateAsync(list, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task DeleteUserProfileHandler_WhenProfileExists_ShouldDeletePermanently()
    {
        var profile = new UserProfile("auth-lgpd-1", "Maicon", "maicon@listua.app", "google");

        var repoMock = new Mock<IUserProfileRepository>();
        repoMock.Setup(r => r.GetByAuthUserIdAsync("auth-lgpd-1", It.IsAny<CancellationToken>()))
            .ReturnsAsync(profile);

        var handler = new DeleteUserProfileHandler(repoMock.Object);

        var response = await handler.HandleAsync(new DeleteUserProfileCommand("auth-lgpd-1"));

        response.Deleted.Should().BeTrue();
        repoMock.Verify(r => r.DeleteAsync(profile, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task DeleteUserProfileHandler_WhenProfileNotFound_ShouldNotCallDelete()
    {
        var repoMock = new Mock<IUserProfileRepository>();
        repoMock.Setup(r => r.GetByAuthUserIdAsync("inexistente", It.IsAny<CancellationToken>()))
            .ReturnsAsync((UserProfile?)null);

        var handler = new DeleteUserProfileHandler(repoMock.Object);

        var response = await handler.HandleAsync(new DeleteUserProfileCommand("inexistente"));

        response.Deleted.Should().BeFalse();
        repoMock.Verify(r => r.DeleteAsync(It.IsAny<UserProfile>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task UpdateShoppingItemHandler_WhenItemExists_ShouldUpdateDetailsAndPersist()
    {
        var list = new ShoppingList("Mercado", "Mercado");
        var item = list.AddItem("Leite", Quantity.Create(1, "un"));

        var repoMock = new Mock<IShoppingListRepository>();
        repoMock.Setup(r => r.GetByIdAsync(list.Id, It.IsAny<CancellationToken>()))
            .ReturnsAsync(list);

        var handler = new Listua.Application.ShoppingLists.UseCases.UpdateItem.UpdateShoppingItemHandler(repoMock.Object);

        var response = await handler.HandleAsync(
            new Listua.Application.ShoppingLists.UseCases.UpdateItem.UpdateShoppingItemCommand(
                list.Id,
                item.Id,
                "Leite Desnatado",
                3m,
                "L",
                "Sem lactose",
                6.50m,
                null));

        response.Found.Should().BeTrue();
        response.Name.Should().Be("Leite Desnatado");
        response.Quantity.Should().Be(3m);
        response.Unit.Should().Be("L");
        response.EstimatedPrice.Should().Be(6.50m);
        repoMock.Verify(r => r.UpdateAsync(list, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task DeleteShoppingListHandler_WhenListExists_ShouldDeletePermanently()
    {
        var list = new ShoppingList("Temp", "Mercado");
        var repoMock = new Mock<IShoppingListRepository>();
        repoMock.Setup(r => r.GetByIdAsync(list.Id, It.IsAny<CancellationToken>()))
            .ReturnsAsync(list);

        var handler = new Listua.Application.ShoppingLists.UseCases.Delete.DeleteShoppingListHandler(repoMock.Object);

        var response = await handler.HandleAsync(
            new Listua.Application.ShoppingLists.UseCases.Delete.DeleteShoppingListCommand(list.Id));

        response.Deleted.Should().BeTrue();
        repoMock.Verify(r => r.DeleteAsync(list, It.IsAny<CancellationToken>()), Times.Once);
    }
}
