using System.Text.Json;
using Listua.Application.Shared.UseCases.Abstractions;
using Listua.Domain.Interfaces;

namespace Listua.Application.History.UseCases.GetAll;

public sealed class GetShoppingHistoryHandler(IShoppingHistoryRepository repository)
    : IHandler<GetShoppingHistoryCommand, GetShoppingHistoryResponse>
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public async Task<GetShoppingHistoryResponse> HandleAsync(
        GetShoppingHistoryCommand command,
        CancellationToken cancellationToken = default)
    {
        var entries = await repository.GetAllForUserAsync(command.AuthUserId, cancellationToken);
        var dtos = entries.Select(entry =>
        {
            List<ShoppingHistoryItemDto> items;
            try
            {
                items = JsonSerializer.Deserialize<List<ShoppingHistoryItemDto>>(entry.ItemsJson, JsonOptions) ?? [];
            }
            catch (JsonException)
            {
                items = [];
            }

            return new ShoppingHistoryEntryDto(
                entry.Id,
                entry.SourceListId,
                entry.Title,
                entry.Category,
                entry.TotalSpent,
                entry.ItemsCount,
                entry.CompletedAtUtc,
                items);
        }).ToList();

        return new GetShoppingHistoryResponse(dtos);
    }
}
