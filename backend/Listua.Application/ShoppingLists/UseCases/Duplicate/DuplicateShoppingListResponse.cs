using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.Duplicate;

public sealed record DuplicateShoppingListResponse(
    bool Found,
    Guid? NewListId,
    string? Title,
    int CopiedItemsCount,
    bool Forbidden = false) : IResponse;
