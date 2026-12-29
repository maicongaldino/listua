namespace Listua.API.Endpoints.Contracts;

public sealed record UpdateItemRequest(
    string Name,
    decimal Quantity,
    string Unit,
    string? Notes,
    decimal? EstimatedPrice,
    string? PhotoUrl);
