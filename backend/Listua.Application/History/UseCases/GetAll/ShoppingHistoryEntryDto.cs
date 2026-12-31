namespace Listua.Application.History.UseCases.GetAll;

public sealed record ShoppingHistoryEntryDto(
    Guid Id,
    Guid? SourceListId,
    string Title,
    string Category,
    decimal TotalSpent,
    int ItemsCount,
    DateTimeOffset CompletedAtUtc,
    IReadOnlyCollection<ShoppingHistoryItemDto> Items);
