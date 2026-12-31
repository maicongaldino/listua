namespace Listua.Application.ShoppingLists.UseCases.GetAll;

public sealed record ShoppingItemDto(
    Guid Id,
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    bool IsPurchased,
    string? PurchasedBy,
    string? AddedBy = null,
    string? AddedByAuthUserId = null);
