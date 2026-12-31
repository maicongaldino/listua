namespace Listua.API.Endpoints.Contracts;

public sealed record JoinListRequest(string DisplayName, string? GuestId = null);
