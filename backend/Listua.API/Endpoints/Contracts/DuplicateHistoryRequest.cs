namespace Listua.API.Endpoints.Contracts;

public sealed record DuplicateHistoryRequest(string? NewTitle = null, string? OwnerName = null);
