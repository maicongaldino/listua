namespace Listua.Application.ShoppingLists.UseCases.GetAll;

public sealed record ShoppingParticipantDto(
    Guid Id,
    string DisplayName,
    string Role,
    string? AuthUserId,
    DateTimeOffset JoinedAtUtc);
