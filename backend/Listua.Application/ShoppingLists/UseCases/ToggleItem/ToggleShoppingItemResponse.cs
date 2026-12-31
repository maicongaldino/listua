using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.ToggleItem;

public sealed record ToggleShoppingItemResponse(
    bool Found,
    Guid? ItemId,
    bool IsPurchased,
    bool ListCompleted,
    double CompletionRatio,
    bool Forbidden = false) : IResponse;
