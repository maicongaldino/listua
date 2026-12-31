using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.UpdateItem;

public sealed record UpdateShoppingItemResponse(
    bool Found,
    Guid? ItemId,
    string? Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    bool Forbidden = false) : IResponse;
