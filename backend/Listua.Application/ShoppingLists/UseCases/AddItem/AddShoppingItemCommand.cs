using Listua.Application.Shared.UseCases.Abstractions;

namespace Listua.Application.ShoppingLists.UseCases.AddItem;

public sealed record AddShoppingItemCommand(
    Guid ShoppingListId,
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    string? Barcode,
    string? AddedBy = null,
    string? AddedByAuthUserId = null,
    string? ShareCode = null) : ICommand;
