namespace Listua.API.Endpoints.Contracts;

public sealed record AddItemRequest(
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl,
    string? Barcode,
    string? AddedBy = null);
