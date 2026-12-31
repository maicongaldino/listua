namespace Listua.Application.History.UseCases.GetAll;

public sealed record ShoppingHistoryItemDto(
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    string? Barcode);
