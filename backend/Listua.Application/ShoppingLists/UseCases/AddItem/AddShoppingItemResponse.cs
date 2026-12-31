using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.AddItem;

public sealed record AddShoppingItemResponse(
    bool Found,
    Guid? ItemId,
    string? Name,
    decimal Quantity,
    string Unit,
    decimal? EstimatedPrice,
    bool Forbidden = false) : IResponse;
