using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.RemoveItem;

public sealed record RemoveShoppingItemResponse(bool Found, bool Forbidden = false) : IResponse;
