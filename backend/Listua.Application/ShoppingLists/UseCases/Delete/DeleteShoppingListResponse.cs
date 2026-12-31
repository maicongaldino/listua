using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Delete;

public sealed record DeleteShoppingListResponse(bool Deleted, bool Forbidden = false) : IResponse;
